"""Local Git and API fixtures for the managed writer."""

import base64
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch


from scripts import regenerate_managed as writer
TARGET = "refs/heads/model/bpdsk-synthetic-editor/17"
REQUEST = "ab38efac-857a-4b9e-852d-b76f5bc4bf7e"
RESULT = "2" * 40
RETIRED_LAYOUTS = (
    "model/layouts/agent/agent_hartland.ttrg",
    "model/layouts/agent/agent_hartland_db.ttrg",
)


class ManagedWriterTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.seed = self.root / "seed"
        self.builder = self.root / "build"
        self.publisher = self.root / "publish"
        subprocess.run(["git", "init", "-q", "-b", "master", self.seed], check=True)
        for key, value in (("user.name", "Fixture"), ("user.email", "fixture@example.test")):
            self.git(self.seed, "config", key, value)
        for name in writer.INPUT_PATHS:
            self.write(self.seed, name if name.endswith(".toml") else f"{name}/source", "master\n")
        for name in (
            "toolchain.lock", "scripts/writer.py",
            "automation/example/source.ttrp", "automation/example/old.bundle/old.yaml",
            "generated/README.md",
        ):
            self.write(self.seed, name, "master\n")
        self.write(self.seed, "generated/model.tar.zst", b"\x00\x12")
        self.git(self.seed, "add", ".")
        self.git(self.seed, "commit", "-qm", "trusted master")
        self.master = self.git(self.seed, "rev-parse", "HEAD").decode().strip()
        self.git(self.seed, "switch", "-q", "-c", TARGET.removeprefix("refs/heads/"))
        for name in ("model/source", "scripts/writer.py", *RETIRED_LAYOUTS):
            self.write(self.seed, name, "branch\n")
        self.git(self.seed, "add", ".")
        self.git(self.seed, "commit", "-qm", "branch changes")
        self.expected = self.git(self.seed, "rev-parse", "HEAD").decode().strip()
        self.binding = dict(target_ref=TARGET, expected_head=self.expected, request_id=REQUEST)
        for checkout in (self.builder, self.publisher):
            subprocess.run(["git", "clone", "-q", "-b", "master", self.seed, checkout], check=True)
        self.patch = self.root / "derived.patch"
        self.patch.touch()
        self.env = {
            "TARGET_REF": TARGET, "EXPECTED_HEAD": self.expected, "REQUEST_ID": REQUEST,
            "GITHUB_WORKFLOW_REF": f"{writer.REPOSITORY}/.github/workflows/regenerate-managed.yml@refs/heads/master",
            "GITHUB_REF": "refs/heads/master", "GITHUB_RUN_ATTEMPT": "1", "GITHUB_EVENT_NAME": "workflow_dispatch",
            "LIFECYCLE_BOT_ID": "42", "DISPATCH_SENDER_ID": "42", "DISPATCH_SENDER_TYPE": "Bot",
        }
        cwd = Path.cwd()
        self.addCleanup(os.chdir, cwd)

    def git(self, repo, *args):
        return subprocess.check_output(["git", "-C", repo, *args])

    def write(self, repo, name, contents):
        file = repo / name
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_bytes(contents if isinstance(contents, bytes) else contents.encode())

    def prepare(self):
        os.chdir(self.builder)
        writer.prepare_build(self.binding)

    def candidate(self):
        os.chdir(self.publisher)
        return writer.candidate(self.binding, self.patch)

    def emit_patch(self):
        self.git(self.builder, "add", ".")
        self.patch.write_bytes(self.git(self.builder, "diff", "--cached", "--binary", "--no-renames", "HEAD"))

    def ref_response(self, oid):
        return dict(ref=TARGET, object=dict(type="commit", sha=oid))

    def test_request_rejects_noncanonical_refs_and_sha(self):
        with patch.dict(os.environ, self.env):
            self.assertEqual(writer.request(), self.binding)
            for value in ("model/bpdsk-editor/17", "refs/heads/model/editor/17",
                          "refs/heads/model/bpdsk-editor--bad/17", "refs/heads/model/bpdsk-editor/017",
                          "refs/tags/model/bpdsk-editor/17", TARGET + "/extra"):
                with self.subTest(value=value), patch.dict(os.environ, {"TARGET_REF": value}):
                    with self.assertRaises(ValueError):
                        writer.request()
            with patch.dict(os.environ, {"EXPECTED_HEAD": "master"}), self.assertRaises(ValueError):
                writer.request()

    def test_master_first_attempt_and_lifecycle_actor(self):
        with patch.dict(os.environ, self.env):
            writer.verify_dispatch()
            for key, value in (("GITHUB_REF", TARGET), ("GITHUB_RUN_ATTEMPT", "2"),
                               ("GITHUB_EVENT_NAME", "pull_request"), ("DISPATCH_SENDER_ID", "43"),
                               ("DISPATCH_SENDER_TYPE", "User"), ("LIFECYCLE_BOT_ID", "")):
                with self.subTest(key=key), patch.dict(os.environ, {key: value}):
                    with self.assertRaises(ValueError):
                        writer.verify_dispatch()

    def test_build_uses_branch_data_and_keeps_master_code(self):
        self.prepare()
        self.assertEqual((self.builder / "model/source").read_text(), "branch\n")
        self.assertEqual((self.builder / "scripts/writer.py").read_text(), "master\n")
        self.assertEqual(self.git(self.builder, "status", "--porcelain"), b"")
        self.assertEqual(self.git(self.builder, "rev-parse", "HEAD^").decode().strip(), self.master)

    def test_binary_model_and_recipe_delta_keeps_publisher_on_master(self):
        self.prepare()
        revised = {
            "generated/model.tar.zst": b"\0\xff",
            "automation/example/derived.ttrd": b"provenance\n",
            "automation/example/derived.ttrp": b"canonical\n",
            "automation/example/derived.bundle/file.yaml": b"bundle\n",
        }
        for name, contents in revised.items():
            self.write(self.builder, name, contents)
        old = "automation/example/old.bundle/old.yaml"
        (self.builder / old).unlink()
        self.emit_patch()
        changes = self.candidate()
        self.assertEqual({row["path"]: base64.b64decode(row["contents"]) for row in changes["additions"]}, revised)
        self.assertEqual(changes["deletions"], [{"path": old}])
        self.assertEqual(self.git(self.publisher, "rev-parse", "HEAD").decode().strip(), self.master)
        self.assertEqual(self.git(self.publisher, "status", "--porcelain"), b"")

    def test_old_branch_layouts_are_preserved_but_cannot_be_published(self):
        self.prepare()
        for name in RETIRED_LAYOUTS:
            self.assertEqual((self.builder / name).read_text(), "branch\n")
        self.assertEqual(self.candidate(), {"additions": [], "deletions": []})

        for name in RETIRED_LAYOUTS:
            for content in (None, "rebuilt layout\n"):
                with self.subTest(path=name, deleted=content is None):
                    if content is None:
                        (self.builder / name).unlink()
                    else:
                        self.write(self.builder, name, content)
                    self.emit_patch()
                    with self.assertRaisesRegex(ValueError, "outside the generated artifacts"):
                        self.candidate()
                    self.git(self.builder, "reset", "--hard", "HEAD")

        self.write(self.builder, "model/layouts/agent/new.ttrg", "new layout\n")
        self.emit_patch()
        with self.assertRaisesRegex(ValueError, "outside the generated artifacts"):
            self.candidate()

    def test_writer_refuses_authored_paths_even_with_new_sidecar(self):
        self.prepare()
        for name in ("model/source", "generated/README.md", "scripts/injected.py", "automation/example/source.ttrp"):
            with self.subTest(name=name):
                self.write(self.builder, name, "unexpected\n")
                if name.endswith(".ttrp"):
                    self.write(self.builder, "automation/example/source.ttrd", "new sidecar\n")
                self.emit_patch()
                with self.assertRaisesRegex(ValueError, "outside the generated artifacts"):
                    self.candidate()
                self.git(self.builder, "reset", "--hard", "HEAD")

    def test_writer_refuses_executable_or_symlink_artifacts(self):
        self.prepare()
        self.git(self.builder, "config", "core.filemode", "true")
        artifact = self.builder / "generated/model.tar.zst"
        artifact.chmod(0o755)
        self.emit_patch()
        with self.assertRaisesRegex(ValueError, "regular non-executable"):
            self.candidate()
        artifact.unlink()
        artifact.symlink_to("../toolchain.lock")
        self.emit_patch()
        with self.assertRaisesRegex(ValueError, "regular non-executable"):
            self.candidate()

    def test_writer_refuses_advanced_or_missing_target_before_publish(self):
        self.git(self.seed, "commit", "--allow-empty", "-qm", "concurrent save")
        with self.assertRaisesRegex(ValueError, "managed ref moved"):
            self.candidate()
        self.git(self.seed, "switch", "-q", "master")
        self.git(self.seed, "update-ref", "-d", TARGET)
        with self.assertRaises(subprocess.CalledProcessError):
            self.candidate()

    def test_build_refuses_a_branch_supplied_toolchain(self):
        self.write(self.seed, "toolchain.lock", "different\n")
        self.git(self.seed, "commit", "-qam", "branch pin")
        self.binding["expected_head"] = self.git(self.seed, "rev-parse", "HEAD").decode().strip()
        with self.assertRaisesRegex(ValueError, "toolchain.lock differs"):
            self.prepare()

    def test_current_receipt_requires_existing_exact_head_and_does_not_mutate(self):
        changes = self.candidate()
        with patch.object(writer, "api", return_value=self.ref_response(self.expected)) as api:
            self.assertEqual(writer.publish(self.binding, changes),
                             dict(self.binding, outcome="current", result_head=self.expected))
            api.assert_called_once_with(f"repos/{writer.REPOSITORY}/git/ref/{TARGET[5:]}")
        with patch.object(writer, "api", return_value=self.ref_response(RESULT)), self.assertRaises(ValueError):
            writer.publish(self.binding, changes)

    def test_updated_receipt_requires_exact_parent_and_expected_head_cas(self):
        changes = dict(additions=[{"path": "generated/model.tar.zst", "contents": "AA=="}], deletions=[])
        mutation = {"data": {"createCommitOnBranch": {"clientMutationId": REQUEST, "commit": {
            "oid": RESULT, "parents": {"nodes": [{"oid": self.expected}]},
        }}}}
        with patch.object(writer, "api", side_effect=[mutation, self.ref_response(RESULT)]) as api:
            self.assertEqual(writer.publish(self.binding, changes), dict(self.binding, outcome="updated", result_head=RESULT))
            endpoint, body = api.call_args_list[0].args
            self.assertEqual(endpoint, "graphql")
            inputs = body["variables"]["input"]
            self.assertEqual(inputs["branch"], {
                "repositoryNameWithOwner": "Collite/ttr-demo",
                "branchName": "model/bpdsk-synthetic-editor/17",
            })
            self.assertEqual(inputs["expectedHeadOid"], self.expected)
            self.assertEqual(inputs["fileChanges"], changes)
            self.assertEqual(api.call_args_list[1].args, (f"repos/{writer.REPOSITORY}/git/ref/{TARGET[5:]}",))
        with patch.object(writer, "api", side_effect=[mutation, self.ref_response("3" * 40)]):
            with self.assertRaisesRegex(ValueError, "changed before receipt"):
                writer.publish(self.binding, changes)
        with patch.object(writer, "api", return_value={"errors": [{"message": "head moved"}]}) as api:
            with self.assertRaisesRegex(ValueError, "refused"):
                writer.publish(self.binding, changes)
            self.assertEqual(api.call_count, 1)


if __name__ == "__main__":
    unittest.main()
