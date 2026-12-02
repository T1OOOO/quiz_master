"""Add an APK signed with the expected certificate to an update channel."""

import argparse
import hashlib
import json
import os
import re
import subprocess
import tempfile
from pathlib import Path

from bundle import write_pointer

PACKAGE = "org.kotopedia.quiz.shell"


def inspect(apk: Path, aapt: Path, apksigner: Path, certificate: str) -> tuple[int, str]:
    badging = subprocess.check_output([str(aapt), "dump", "badging", str(apk)], encoding="utf-8")
    package = re.search(r"^package: name='([^']+)' versionCode='(\d+)' versionName='([^']+)'",
                        badging, re.MULTILINE)
    if not package or package[1] != PACKAGE or "application-debuggable" in badging:
        raise ValueError("Expected a non-debug Quizipedia shell APK")
    verification = subprocess.check_output(
        [str(apksigner), "verify", "--print-certs", str(apk)], encoding="utf-8")
    signers = re.findall(r"^Signer #\d+ certificate SHA-256 digest: ([0-9a-fA-F]+)",
                         verification, re.MULTILINE)
    expected = certificate.replace(":", "").lower()
    if not re.fullmatch(r"[0-9a-f]{64}", expected) or [sha.lower() for sha in signers] != [expected]:
        raise ValueError("The APK does not have the expected signing certificate")
    return int(package[2]), package[3]


def publish(channel: Path, apk: Path, code: int, name: str, *,
            certificate: str | None = None, light_source: str | None = None) -> dict:
    if not (0 < code <= 2100000000 and 0 < len(name) <= 64):
        raise ValueError("Invalid Android version")
    size = apk.stat().st_size
    if not 0 < size <= 100 * 1024 * 1024:
        raise ValueError("Invalid APK file size")
    root = channel / "android"
    root.mkdir(parents=True, exist_ok=True)
    lock = root / ".publish-lock"
    lock.mkdir()
    try:
        data = apk.read_bytes()
        latest = root / "latest.json"
        if latest.exists() and code <= json.loads(latest.read_text(encoding="utf-8"))["versionCode"]:
            raise ValueError("Android versionCode must increase")
        filename = f"quizipedia-{code}.apk"
        target = root / filename
        if target.exists():
            if target.read_bytes() != data:
                raise ValueError("An APK for this versionCode already exists")
        else:
            with tempfile.NamedTemporaryFile(dir=root, delete=False) as file:
                temporary = Path(file.name)
                file.write(data)
            try:
                os.replace(temporary, target)
            finally:
                temporary.unlink(missing_ok=True)
        metadata = {"versionCode": code, "versionName": name, "file": filename,
                    "size": len(data), "sha256": hashlib.sha256(data).hexdigest()}
        if certificate:
            metadata["certificate_sha256"] = certificate
        if light_source:
            metadata["light_source"] = light_source
        write_pointer(latest, metadata)
        return metadata
    finally:
        lock.rmdir()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("apk", type=Path)
    parser.add_argument("--channel", type=Path, required=True)
    parser.add_argument("--aapt", type=Path, required=True)
    parser.add_argument("--apksigner", type=Path, required=True)
    parser.add_argument("--certificate", required=True, help="SHA-256 of the release certificate")
    parser.add_argument("--light-source", help="SHA-256 of the Light native source tree")
    args = parser.parse_args()
    code, name = inspect(args.apk, args.aapt, args.apksigner, args.certificate)
    if args.light_source and not re.fullmatch(r"[0-9a-f]{64}", args.light_source):
        parser.error("Invalid Light source fingerprint")
    print(json.dumps(publish(args.channel, args.apk, code, name,
                             certificate=args.certificate.replace(":", "").lower(),
                             light_source=args.light_source)))


if __name__ == "__main__":
    main()
