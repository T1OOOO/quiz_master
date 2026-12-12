"""Prepare an immutable Android web release and the small APK startup bundle."""

import argparse
import base64
import hashlib
import json
import os
import re
import shutil
import tarfile
import tempfile
from pathlib import Path

ROOT_FILES = {
    "index.html", "main.dart.js", "flutter.js", "flutter_bootstrap.js",
    "startup.js", "startup.css", "favicon.png", "manifest.json",
    "atlas-overview.webp", "version.json",
}
PREFIXES = {"assets", "canvaskit", "icons", "flags", "app-libs"}
REQUIRED = {
    "index.html", "main.dart.js", "flutter_bootstrap.js",
    "canvaskit/canvaskit.js", "canvaskit/canvaskit.wasm",
    "canvaskit/chromium/canvaskit.js", "canvaskit/chromium/canvaskit.wasm",
    "assets/AssetManifest.bin.json", "assets/FontManifest.json",
}
MAPLIBRE_CDN = b"https://unpkg.com/maplibre-gl@6.4.1/dist/"
MAPLIBRE_SHA512 = (
    "KzxQKtfBu/pSz1C+yW1hNS9eyj2h2lC7ufdAi6/SEt177n3oAfDfmUmslR"
    "fJdXY7ReAFBcnvwsqmiyoDhtA9GQ=="
)
MAX_FILE = 64 * 1024 * 1024


def allowed(path: str) -> bool:
    parts = path.split("/")
    return (
        (path in ROOT_FILES or (len(parts) > 1 and parts[0] in PREFIXES))
        and len(path) <= 350
        and all(re.fullmatch(r"[A-Za-z0-9_@.-]+", p) and p not in (".", "..") for p in parts)
    )


def startup(path: str) -> bool:
    return (
        path in ROOT_FILES
        or path.startswith(("assets/AssetManifest.", "assets/FontManifest.", "assets/fonts/",
                            "assets/packages/", "icons/", "canvaskit/", "app-libs/"))
        or path in {
            "assets/NOTICES",
            "assets/assets/catalog.json",
            "assets/assets/fonts/PlayfairDisplay.ttf",
            "assets/assets/quizipedia/home-earth.webp",
            "assets/assets/quizipedia/home-quizzes.webp",
            "assets/assets/quizipedia/home-chemistry.webp",
            "assets/assets/quizipedia/home-anatomy.webp",
            "assets/assets/quizipedia/media-animals-maine_coon.jpg",
            "assets/assets/quizipedia/media-animals-border_collie.jpg",
            "assets/assets/quizipedia/atlas-home-preview.webp",
            "assets/assets/quizipedia/preview-cinema.webp",
            "assets/assets/quizipedia/preview-anatomy-orientation.webp",
            "assets/assets/quizipedia/preview-geography-countries-hero.webp",
            "assets/assets/quizipedia/preview-eiffel.webp",
        }
    )


def json_bytes(data) -> bytes:
    return (json.dumps(data, separators=(",", ":"), ensure_ascii=False) + "\n").encode()


def write_pointer(path: Path, value: dict) -> None:
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        temp_path = Path(tmp.name)
        tmp.write(json_bytes(value))
    try:
        os.replace(temp_path, path)
    finally:
        temp_path.unlink(missing_ok=True)


def web_files(web: Path, maplibre: Path) -> dict[str, Path | bytes]:
    files = {}
    for path in sorted(web.rglob("*")):
        rel = path.relative_to(web).as_posix()
        if not path.is_file() or not allowed(rel) or rel.endswith((".map", ".symbols", ".gz")):
            continue
        if rel.startswith(("canvaskit/skwasm", "canvaskit/wimp")):
            continue
        files[rel] = path
    if not REQUIRED <= files.keys():
        raise ValueError(f"Flutter Web build is incomplete: {REQUIRED - files.keys()}")

    # Keep the Android copy self-contained, without changing the browser deployment.
    bootstrap = (web / "flutter_bootstrap.js").read_bytes()
    old_loader = b"_flutter.loader.load({"
    if bootstrap.count(old_loader) == 1:
        replacement = b'_flutter.loader.load({config:{canvasKitBaseUrl:"/canvaskit/"},'
    else:
        old_loader = b"_flutter.loader.load();"
        if bootstrap.count(old_loader) != 1:
            raise ValueError("Unexpected Flutter loader in this build")
        replacement = b'_flutter.loader.load({config:{canvasKitBaseUrl:"/canvaskit/"}});'
    files["flutter_bootstrap.js"] = bootstrap.replace(old_loader, replacement, 1)
    for name in ("main.dart.js", "startup.js"):
        data = (web / name).read_bytes()
        if MAPLIBRE_CDN not in data:
            raise ValueError(f"Pinned MapLibre source changed in {name}")
        files[name] = data.replace(MAPLIBRE_CDN, b"/app-libs/")

    digest = base64.b64encode(hashlib.sha512(maplibre.read_bytes()).digest()).decode()
    if digest != MAPLIBRE_SHA512:
        raise ValueError("MapLibre package checksum does not match")
    with tarfile.open(maplibre, "r:gz") as archive:
        for name in ("maplibre-gl.mjs", "maplibre-gl-shared.mjs",
                     "maplibre-gl-worker.mjs", "maplibre-gl.css"):
            with archive.extractfile(f"package/dist/{name}") as f:
                files[f"app-libs/{name}"] = f.read()
        with archive.extractfile("package/LICENSE.txt") as f:
            files["app-libs/LICENSE"] = f.read()
    return files


def publish(channel: Path, build_id: str, generation: int,
            sources: dict[str, Path | bytes]) -> dict:
    if (not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,79}", build_id)
            or build_id == "android" or generation < 0):
        raise ValueError("Invalid build ID or generation")
    channel.mkdir(parents=True, exist_ok=True)
    lock = channel / ".publish-lock"
    lock.mkdir()
    try:
        pointer = channel / "manifest.json"
        target = channel / build_id
        if target.exists():
            raise ValueError("A published build ID is immutable")
        if pointer.exists() and generation <= json.loads(pointer.read_text(encoding="utf-8"))["generation"]:
            raise ValueError("The generation must increase")
        with tempfile.TemporaryDirectory(dir=channel, prefix=".incoming-") as tmp:
            incoming = Path(tmp) / build_id
            incoming.mkdir()
            files = {}
            for path, item in sorted(sources.items()):
                if not allowed(path):
                    raise ValueError(f"Unexpected web asset: {path}")
                data = item.read_bytes() if isinstance(item, Path) else item
                if len(data) > MAX_FILE:
                    raise ValueError(f"Asset exceeds download limit: {path}")
                destination = incoming / path
                destination.parent.mkdir(parents=True, exist_ok=True)
                destination.write_bytes(data)
                files[path] = {"sha256": hashlib.sha256(data).hexdigest(),
                               "size": len(data), "startup": startup(path)}
            manifest = {"schema": 1, "build_id": build_id, "generation": generation, "files": files}
            if sum(f["size"] for f in files.values() if f["startup"]) > MAX_FILE:
                raise ValueError("Startup bundle exceeds the Android download limit")
            if len(json_bytes(manifest)) > 2 * 1024 * 1024:
                raise ValueError("Manifest exceeds the Android download limit")
            incoming.rename(target)
            write_pointer(pointer, manifest)
        return manifest
    finally:
        lock.rmdir()


def seed(destination: Path, channel: Path, manifest: dict) -> None:
    if destination.exists():
        raise FileExistsError(destination)
    destination.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=destination.parent, prefix=".seed-") as tmp:
        incoming = Path(tmp) / "web"
        incoming.mkdir()
        for path, file in manifest["files"].items():
            if file["startup"]:
                target = incoming / path
                target.parent.mkdir(parents=True, exist_ok=True)
                shutil.copyfile(channel / manifest["build_id"] / path, target)
        (incoming / "bundle-manifest.json").write_bytes(json_bytes(manifest))
        incoming.rename(destination)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    for option in ("web", "maplibre", "channel"):
        parser.add_argument("--" + option, type=Path, required=True)
    parser.add_argument("--seed", type=Path)
    parser.add_argument("--build-id", required=True)
    parser.add_argument("--generation", type=int, required=True)
    args = parser.parse_args()
    if args.seed and args.seed.exists():
        parser.error("Choose a new output location for --seed")
    manifest = publish(args.channel, args.build_id, args.generation, web_files(args.web, args.maplibre))
    if args.seed:
        seed(args.seed, args.channel, manifest)
    print(f"{args.build_id}: {len(manifest['files'])} files")


if __name__ == "__main__":
    main()
