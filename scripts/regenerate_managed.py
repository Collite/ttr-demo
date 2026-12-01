"""Prepare and publish a Studio regeneration on a verified managed head."""

import argparse
import base64
import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess
import tempfile

from .recipe_paths import derived


REPOSITORY = "Collite/ttr-demo"
MANAGED_REF = re.compile(r"refs/heads/model/bpdsk-[a-z0-9]+(?:-[a-z0-9]+)*/[1-9][0-9]*")
OID = re.compile(r"[0-9a-f]{40}")
REQUEST_ID = re.compile(r"[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}")
INPUT_PATHS = ("model", "automation", "authoring-stubs", "agents", "lexicon", "generated", "modeler.toml")
LAYOUT_HELPER = "model/tests/project-harness.mjs"  # imported by scripts/agent-layout.mjs
ARCHIVES = {"generated/lexicon.tar.zst", "generated/model.tar.zst", "generated/resolved-packages.json"}
LAYOUT = re.compile(r"model/layouts/agent/[^/]+\.ttrg")
COMMIT = """
mutation($input: CreateCommitOnBranchInput!) {
  createCommitOnBranch(input: $input) {
    commit { oid parents(first: 1) { nodes { oid } } }
    clientMutationId
  }
}
"""


def git(*args, env=None):
    return subprocess.check_output(["git", *args], env=env)


def head(ref="HEAD"):
    return git("rev-parse", "--verify", f"{ref}^{{commit}}").decode().strip()


def request():
    target_ref, expected_head, request_id = (
        os.environ.get(name, "") for name in ("TARGET_REF", "EXPECTED_HEAD", "REQUEST_ID")
    )
    if not MANAGED_REF.fullmatch(target_ref):
        raise ValueError("target_ref is outside the managed bp-dsk ref grammar")
    if not OID.fullmatch(expected_head) or not REQUEST_ID.fullmatch(request_id):
        raise ValueError("invalid expected_head or request_id")
    return dict(target_ref=target_ref, expected_head=expected_head, request_id=request_id)


def verify_dispatch():
    if (os.environ["GITHUB_WORKFLOW_REF"] != f"{REPOSITORY}/.github/workflows/regenerate-managed.yml@refs/heads/master"
            or os.environ["GITHUB_REF"] != "refs/heads/master"
            or os.environ["GITHUB_EVENT_NAME"] != "workflow_dispatch"
            or os.environ["GITHUB_RUN_ATTEMPT"] != "1"):
        raise ValueError("managed regeneration requires a first-attempt dispatch on master")
    lifecycle_actor = os.environ.get("LIFECYCLE_BOT_ID", "")
    if (not lifecycle_actor.isdecimal() or os.environ.get("DISPATCH_SENDER_TYPE") != "Bot"
            or os.environ.get("DISPATCH_SENDER_ID") != lifecycle_actor):
        raise ValueError("managed regeneration requires the configured Studio lifecycle App sender")


def fetch_expected(binding):
    git("fetch", "--quiet", "--no-tags", "--depth=1", "--refmap=", "origin", binding["target_ref"])
    if head("FETCH_HEAD") != binding["expected_head"]:
        raise ValueError("managed ref moved before regeneration")


def verify_lock(target, master):
    lock = ("toolchain.lock",)
    if tree(target, lock) != tree(master, lock):
        raise ValueError("managed branch toolchain.lock differs from trusted master")


def tree(ref, paths=()):
    entries = {}
    for row in git("ls-tree", "-r", "-z", ref, "--", *paths).split(b"\0"):
        if row:
            metadata, name = row.split(b"\t", 1)
            mode, _, oid = metadata.decode().split()
            entries[name.decode()] = (mode, oid)
    return entries


def prepare_build(binding):
    master = head()
    fetch_expected(binding)
    target = binding["expected_head"]
    verify_lock(target, master)
    if any(mode != "100644" for mode, _ in tree(target, INPUT_PATHS).values()):
        raise ValueError("managed regeneration inputs must be regular non-executable files")
    # Overlay only data on trusted code. Establish a baseline for the local script's authored-file checks.
    git("restore", f"--source={target}", "--staged", "--worktree", "--", *INPUT_PATHS)
    git("restore", f"--source={master}", "--staged", "--worktree", "--", LAYOUT_HELPER)
    baseline = git(
        "-c", "user.name=Studio regeneration", "-c", "user.email=studio-regeneration@users.noreply.github.com",
        "commit-tree", git("write-tree").decode().strip(), "-p", master, "-m", "Managed build inputs",
    ).decode().strip()
    git("reset", "--soft", baseline)


def regular(entries, path):
    return entries.get(str(path), (None,))[0] == "100644"


def validate_path(name, before, after):
    path = PurePosixPath(name)
    if path.is_absolute() or name != path.as_posix() or any(
        part.casefold() in {"..", ".git", ".gitattributes", ".gitignore", ".gitmodules"}
        or "\\" in part or any(ord(char) < 32 for char in part) for part in path.parts
    ):
        raise ValueError(f"unsafe artifact path: {name!r}")
    for entries in (before, after):
        if name in entries and not regular(entries, path):
            raise ValueError(f"artifact must be a regular non-executable file: {name!r}")
    if name in ARCHIVES or LAYOUT.fullmatch(name):
        return
    if path.parts[0] == "automation" and all(
        derived(path, lambda sidecar: regular(entries, sidecar))
        for entries in (before, after) if name in entries
    ):
        return
    raise ValueError(f"change outside the generated artifacts: {name!r}")


def candidate(binding, patch):
    fetch_expected(binding)
    target = binding["expected_head"]
    verify_lock(target, head())
    if not patch.is_file() or patch.is_symlink():
        raise ValueError("missing or invalid regeneration patch")
    with tempfile.TemporaryDirectory() as tmp:
        index_env = dict(os.environ, GIT_INDEX_FILE=str(Path(tmp) / "index"))
        git("read-tree", target, env=index_env)
        if patch.stat().st_size:
            git("apply", "--cached", "--binary", str(patch.resolve()), env=index_env)
        after = tree(git("write-tree", env=index_env).decode().strip())
    before = tree(target)
    additions, deletions = [], []
    for path in sorted(before.keys() | after.keys()):
        if before.get(path) == after.get(path):
            continue
        validate_path(path, before, after)
        if path in after:
            blob = git("cat-file", "blob", after[path][1])
            additions.append(dict(path=path, contents=base64.b64encode(blob).decode()))
        else:
            deletions.append(dict(path=path))
    return dict(additions=additions, deletions=deletions)


def api(endpoint, payload=None):
    args = ["gh", "api", endpoint]
    data = None
    if payload is not None:
        args += ["--method", "POST", "--input", "-"]
        data = json.dumps(payload).encode()
    return json.loads(subprocess.check_output(args, input=data))


def verify_ref(target_ref, expected):
    result = api(f"repos/{REPOSITORY}/git/ref/{target_ref.removeprefix('refs/')}")
    if (result["ref"] != target_ref or result["object"]["type"] != "commit"
            or result["object"]["sha"] != expected):
        raise ValueError("managed ref changed before receipt")


def publish(binding, changes):
    target_ref, expected = binding["target_ref"], binding["expected_head"]
    result_head, outcome = expected, "current"
    if any(changes.values()):
        result = api("graphql", dict(query=COMMIT, variables={"input": {
            "branch": {
                "repositoryNameWithOwner": REPOSITORY,
                "branchName": target_ref.removeprefix("refs/heads/"),
            },
            "expectedHeadOid": expected,
            "clientMutationId": binding["request_id"],
            "message": {"headline": f"regenerate: derived artifacts for {expected[:12]}"},
            "fileChanges": changes,
        }}))
        if result.get("errors"):
            raise ValueError("GitHub refused the managed regeneration commit")
        mutation = result["data"]["createCommitOnBranch"]
        commit = mutation["commit"]
        result_head, outcome = commit["oid"], "updated"
        if (mutation["clientMutationId"] != binding["request_id"]
                or not OID.fullmatch(result_head) or result_head == expected
                or commit["parents"]["nodes"] != [{"oid": expected}]):
            raise ValueError("GitHub returned an unexpected commit for managed regeneration")
    verify_ref(target_ref, result_head)
    return dict(binding, outcome=outcome, result_head=result_head)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("prepare-build")
    verify = commands.add_parser("validate")
    verify.add_argument("patch", type=Path)
    verify.add_argument("validated_changes", type=Path)
    write = commands.add_parser("publish")
    write.add_argument("validated_changes", type=Path)
    write.add_argument("receipt", type=Path)
    args = parser.parse_args()
    try:
        verify_dispatch()
        binding = request()
        if args.command == "prepare-build":
            prepare_build(binding)
        elif args.command == "validate":
            changes = candidate(binding, args.patch)
            args.validated_changes.write_text(json.dumps(changes))
            print("true" if any(changes.values()) else "false")
        else:
            receipt = publish(binding, json.loads(args.validated_changes.read_text()))
            args.receipt.write_text(json.dumps(receipt) + "\n")
    except (ValueError, KeyError, TypeError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"managed regeneration: {error}\n")


if __name__ == "__main__":
    main()
