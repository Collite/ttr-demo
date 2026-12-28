"""Render a stopped, network-isolated Kubernetes pilot to stdout. Never contact a cluster."""
import argparse
import base64
import gzip
import hashlib
import io
import json
from pathlib import Path
import re
import tarfile

import yaml

HERE = Path(__file__).resolve().parent
DEPLOY = HERE / "deploy"
ROOT = HERE.parent


def model_archive(expected):
    digest = hashlib.sha256()
    out = io.BytesIO()
    files = sorted(p for p in (ROOT / "model").rglob("*") if p.suffix in {".ttr", ".ttrm"})
    with gzip.GzipFile(fileobj=out, mode="wb", mtime=0) as gz, tarfile.open(
        fileobj=gz, mode="w", format=tarfile.USTAR_FORMAT
    ) as archive:
        for path in [*files, ROOT / "model/connections.toml", ROOT / "modeler.toml"]:
            content = path.read_bytes()
            if path in files:
                digest.update(path.relative_to(ROOT / "model").as_posix().encode() + b"\0" + content + b"\0")
            info = tarfile.TarInfo(path.relative_to(ROOT).as_posix())
            info.size, info.mode = len(content), 0o640
            archive.addfile(info, io.BytesIO(content))
    if digest.hexdigest() != expected:
        raise ValueError("Model content differs from the release manifest")
    return base64.b64encode(out.getvalue()).decode()


def render(namespace, repositories):
    if not re.fullmatch(r"nh-pilot-[a-z0-9][a-z0-9-]{0,40}[a-z0-9]", namespace):
        raise ValueError("Use a new nh-pilot- namespace")
    release = json.loads((ROOT / "data/release.json").read_text())
    deployment = yaml.safe_load((DEPLOY / "deployment.yaml.in").read_text())
    pod = deployment["spec"]["template"]["spec"]
    for container in pod["containers"]:
        name = container["name"]
        if name == "postgres":
            continue
        repo = repositories[name]
        if not re.fullmatch(r"[a-z0-9.-]+(:[0-9]+)?(/[a-z0-9._-]+)+", repo):
            raise ValueError(f"Expected an image repository for {name}, without credentials or tag")
        container["image"] = repo + "@" + container["image"].split("@")[1]

    def resource(kind, name, **fields):
        metadata = {"name": name, "namespace": namespace}
        return dict(apiVersion="v1", kind=kind, metadata=metadata, **fields)

    yield dict(apiVersion="v1", kind="Namespace", metadata={
        "name": namespace, "labels": {"pod-security.kubernetes.io/enforce": "restricted"}})
    policy = resource("NetworkPolicy", "isolate", spec={
        "podSelector": {}, "policyTypes": ["Ingress", "Egress"], "ingress": [], "egress": []})
    policy["apiVersion"] = "networking.k8s.io/v1"
    yield policy
    for name, size in (("nh-pilot-pg", "40Gi"), ("nh-pilot-seed", "10Gi")):
        yield resource("PersistentVolumeClaim", name, spec={
            "accessModes": ["ReadWriteOnce"], "resources": {"requests": {"storage": size}}})

    boot = {f.name: f.read_text() for f in [HERE / "load.sql", HERE / "base.sql",
            HERE / "grants.sql", HERE / "feeds.sql", DEPLOY / "bootstrap.sh"]}
    boot["manifest.sha"] = release["pilot_seed_manifest_sha256"] + "  seed.sha256\n"
    boot["revision"] = hashlib.sha256(json.dumps(boot, sort_keys=True).encode()).hexdigest()
    yield resource("ConfigMap", "bootstrap", immutable=True, data=boot,
                   binaryData={"model.tar.gz": model_archive(release["candidate_model_sha256"])})
    for name, file in (("pg-start", "postgres.sh"), ("worker-settings", "worker.conf")):
        yield resource("ConfigMap", name, immutable=True, data={file: (DEPLOY / file).read_text()})
    deployment["metadata"]["namespace"] = namespace
    yield deployment


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("namespace")
    parser.add_argument("repositories", type=Path)
    args = parser.parse_args()
    resources = list(render(args.namespace, json.loads(args.repositories.read_text())))
    print(yaml.safe_dump_all(resources, sort_keys=False), end="")
