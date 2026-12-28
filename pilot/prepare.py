"""Prepare the two pinned pilot inputs for psql. No database connection."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import tarfile

HERE = Path(__file__).resolve().parent
RELEASE = json.loads((HERE.parent / "data/release.json").read_text())
PREFIX = "new-hartland/pilot/"


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def verified(directory, filename):
    record, = (r for r in RELEASE["data"] if r["file"] == filename and r["world"] == "pilot")
    path = directory / filename
    if path.stat().st_size != record["bytes"] or digest(path) != record["sha256"]:
        raise ValueError(f"Wrong release or damaged input: {filename}")
    return path


def tables(source, dest):
    # The table loader defines the allowlist. Never extract other tar members.
    wanted = set(re.findall(r"FROM '(data/\w+\.csv)'", (HERE / "base.sql").read_text()))
    if len(wanted) != 91:
        raise ValueError("Unexpected table inventory")
    (dest / "data").mkdir()
    with subprocess.Popen(["zstd", "-dc", "--", str(source)], stdout=subprocess.PIPE) as proc:
        with tarfile.open(fileobj=proc.stdout, mode="r|", bufsize=1024**2) as archive:
            for entry in archive:
                if not entry.name.startswith(PREFIX):
                    continue
                name = entry.name[len(PREFIX):]
                if name in wanted:
                    if not entry.isfile():
                        raise ValueError(f"Expected regular file: {name}")
                    with archive.extractfile(entry) as src, (dest / name).open("xb") as out:
                        shutil.copyfileobj(src, out, length=1024**2)
                    wanted.remove(name)
        # Consume any remaining tar padding before checking the decompressor.
        while proc.stdout.read(1024**2):
            pass
    if proc.returncode or wanted:
        raise ValueError(f"Table extraction failed, missing {sorted(wanted)}")


def observations(source, dest):
    spec = (HERE / "feeds.sql").read_text()
    expected = dict(re.findall(r"^\\copy nh_input\.(\w+) \(([^)]+)\)", spec, re.M))
    if len(expected) != 5:
        raise ValueError("Unexpected observation inventory")
    (dest / "feeds").mkdir()
    args = ["pg_restore", "--data-only", "--no-owner", "--no-acl", "--file=-"]
    args.extend("--table=" + name for name in expected)
    # Never execute dump SQL. Keep only the five expected COPY payloads.
    with subprocess.Popen([*args, str(source)], stdout=subprocess.PIPE) as proc:
        for line in proc.stdout:
            if not line.startswith(b"COPY "):
                continue
            match = re.fullmatch(rb"COPY hartland\.(\w+) \(([^;]+)\) FROM stdin;\n", line)
            if not match or expected.pop(match[1].decode(), None) != match[2].decode():
                raise ValueError("Unexpected COPY stream or column order")
            with (dest / "feeds" / (match[1].decode() + ".tsv")).open("xb") as out:
                for row in proc.stdout:
                    if row == b"\\.\n":
                        break
                    out.write(row)
                else:
                    raise ValueError("Truncated COPY stream")
    if proc.returncode or expected:
        raise ValueError(f"Observation extraction failed, missing {sorted(expected)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archives", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    base = verified(args.archives, "nh-pilot-tables.tar.zst")
    dump = verified(args.archives, "nh-pilot-nine-scenes-pg16.dump")
    args.output.mkdir(mode=0o700)
    tables(base, args.output)
    observations(dump, args.output)
    with (args.output / "seed.sha256").open("x") as manifest:
        for path in sorted(args.output.glob("*/*")):
            print(digest(path), " " + path.relative_to(args.output).as_posix(), file=manifest)


if __name__ == "__main__":
    main()
