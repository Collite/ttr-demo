"""Offline publication checks. No application, credentials, data archive or cluster required."""
import base64
import io
from pathlib import Path
import re
import tarfile
import tempfile
import unittest

import prepare
import render


class Pilot(unittest.TestCase):
    def setUp(self):
        self.images = {key: f"registry.example.org/demo/{key}" for key in
                       ("metadata", "translate", "validate", "dispatch", "worker", "query")}

    def test_isolated_staging(self):
        docs = list(render.render("nh-pilot-example", self.images))
        self.assertEqual([x["kind"] for x in docs], [
            "Namespace", "NetworkPolicy", "PersistentVolumeClaim", "PersistentVolumeClaim",
            "ConfigMap", "ConfigMap", "ConfigMap", "Deployment"])
        self.assertEqual(docs[1]["spec"], {"podSelector": {}, "policyTypes": ["Ingress", "Egress"],
                                           "ingress": [], "egress": []})
        deploy = docs[-1]["spec"]
        self.assertEqual(deploy["replicas"], 0)
        self.assertEqual(deploy["strategy"]["type"], "Recreate")
        pod = deploy["template"]["spec"]
        self.assertFalse(pod["automountServiceAccountToken"])
        for c in pod["containers"] + pod["initContainers"]:
            self.assertRegex(c["image"], r"@sha256:[0-9a-f]{64}$")
            self.assertNotIn("registry.invalid", c["image"])
            self.assertTrue(c["securityContext"]["readOnlyRootFilesystem"])
            mounts = {m["name"] for m in c["volumeMounts"]}
            self.assertEqual("worker-key" in mounts, c["name"] in ("prepare", "worker"))
            self.assertEqual("seed" in mounts, c["name"] == "prepare")
        with tarfile.open(fileobj=io.BytesIO(base64.b64decode(
                docs[4]["binaryData"]["model.tar.gz"]))) as model:
            for layer in ("db", "er", "binding"):
                path = f"model/{layer}/pilot-feeds.ttrm"
                self.assertEqual(model.extractfile(path).read(), (render.ROOT / path).read_bytes())

    def test_reject_unsafe_inputs(self):
        with self.assertRaises(ValueError):
            list(render.render("default", self.images))
        self.images["query"] = "https://example.org/query:latest"
        with self.assertRaises(ValueError):
            list(render.render("nh-pilot-example", self.images))
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "nh-pilot-tables.tar.zst"
            path.write_bytes(b"wrong release")
            with self.assertRaises(ValueError):
                prepare.verified(path.parent, path.name)

    def test_grants_and_bindings(self):
        base = (render.HERE / "base.sql").read_text()
        tables = set(re.findall(r'^\\copy hartland\."(\w+)"', base, re.M))
        self.assertEqual(len(tables), 91)
        self.assertFalse(tables & {"document_golden", "gl_journal", "promotion_result",
                                   "cost_pool", "cost_allocation", "return_receipt", "replacement_shipment"})
        grants = (render.HERE / "grants.sql").read_text()
        self.assertEqual(set(re.findall(r'GRANT SELECT ON hartland\."(\w+)"', grants)),
                         (tables - {"return_request_hdr"}) | {"return_request"})
        feeds = (render.HERE / "feeds.sql").read_text()
        entities = (render.ROOT / "model/er/pilot-feeds.ttrm").read_text()
        names = set(re.findall(r'^def entity (\w+)', entities, re.M))
        self.assertEqual(len(names), 5)
        self.assertEqual(names, set(re.findall(r'CREATE VIEW hartland\.(\w+)', feeds)))
        self.assertEqual(names, set(re.findall(r'GRANT SELECT ON hartland\.(\w+)', feeds)))
        self.assertNotRegex(feeds, r"GRANT .*nh_input")


if __name__ == "__main__":
    unittest.main()
