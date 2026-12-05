#!/usr/bin/env python3
"""Prepare and launch a local copy of the original game with Ruffle."""

import argparse
import functools
import hashlib
import http.server
import io
import shutil
import tempfile
import urllib.request
import webbrowser
import zipfile
from pathlib import Path


GAME_URL = "https://cache.armorgames.com/files/games/epic-war-4-6432.swf"
GAME_NAME = "epic-war-4-6432.swf"
GAME_SHA256 = "c26b8def255288c3b8ca3a99c6044a988d86042ebace1fb3a220bad7c0d48158"
RUFFLE_URL = (
    "https://github.com/ruffle-rs/ruffle/releases/download/v0.8.0/"
    "ruffle-0.8.0-web-selfhosted.zip"
)
RUFFLE_SHA256 = "9c08a0220a79dbe410435499d576d7ce6d0f146b4691ceb1e4e4d46ed2cf0bc4"
WINDOWS_PYTHON_URL = (
    "https://www.python.org/ftp/python/3.13.17/python-3.13.17-embed-amd64.zip"
)
WINDOWS_PYTHON_SHA256 = "9e35319bffedab8b36ad44d8f377cb4f1733bcec257a0b6d04d94f01486ddb38"
WINDOWS_LAUNCHER = """@echo off
setlocal
"%~dp0python\\python.exe" "%~dp0play.py" play %*
if errorlevel 1 (
    echo Epic War 4 could not start.
    pause
    exit /b 1
)
"""
HOST = "127.0.0.1"
PORT = 8765
URL = f"http://{HOST}:{PORT}/"

PAGE = """<!doctype html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Epic War 4</title>
<style>
html, body { width: 100%; height: 100%; margin: 0; background: #111; color: white }
body { display: grid; place-items: center }
ruffle-player {
  display: block; overflow: hidden;
  width: min(100vw, 133.333333vh); height: min(100vh, 75vw);
}
</style>
<body>
<script src="./ruffle/ruffle.js"></script>
<script>
const player = window.RufflePlayer.newest().createPlayer();
player.id = "player";
document.body.append(player);
(async () => {
    try {
        await player.ruffle().load({
            url: "./epic-war-4-6432.swf",
            autoplay: "on",
            unmuteOverlay: "hidden",
            allowNetworking: "internal",
            letterbox: "on",
            forceScale: true,
            scale: "showAll"
        });
        window.swfReady = true;
    } catch (error) {
        window.swfError = String(error);
        player.replaceWith(document.createTextNode("Could not load Epic War 4. " + error));
    }
})();
</script>
</body>
</html>
"""


def fetch(url, expected_hash):
    with urllib.request.urlopen(url, timeout=30) as response:
        data = response.read(32 * 1024 * 1024 + 1)
    if len(data) > 32 * 1024 * 1024 or hashlib.sha256(data).hexdigest() != expected_hash:
        raise ValueError(f"Download failed checksum verification: {url}")
    return data


def unpack_flat_zip(data, destination):
    destination.mkdir(parents=True)
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        for entry in archive.infolist():
            name = entry.filename
            if entry.is_dir() or "/" in name or chr(92) in name or name in {".", ".."}:
                raise ValueError(f"Unexpected archive entry: {name}")
            (destination / name).write_bytes(archive.read(entry))


def prepare(destination, windows=False):
    if destination.exists():
        raise FileExistsError(f"Choose a new output directory: {destination}")
    destination.parent.mkdir(parents=True, exist_ok=True)
    game = fetch(GAME_URL, GAME_SHA256)
    runtime = fetch(RUFFLE_URL, RUFFLE_SHA256)
    python_runtime = fetch(WINDOWS_PYTHON_URL, WINDOWS_PYTHON_SHA256) if windows else None
    with tempfile.TemporaryDirectory(dir=destination.parent) as temporary:
        package = Path(temporary) / "package"
        unpack_flat_zip(runtime, package / "ruffle")
        (package / GAME_NAME).write_bytes(game)
        (package / "index.html").write_text(PAGE, encoding="utf-8")
        shutil.copyfile(Path(__file__).resolve(), package / "play.py")
        if python_runtime is not None:
            unpack_flat_zip(python_runtime, package / "python")
            launcher = WINDOWS_LAUNCHER.replace("\n", "\r\n")
            (package / "Play Epic War 4.cmd").write_bytes(launcher.encode("ascii"))
        package.rename(destination)
    print(f"Prepared {destination}")
    print("Open Play Epic War 4.cmd." if windows else "Run python play.py from that folder.")


def play(directory, open_browser):
    for name in ("index.html", GAME_NAME, "ruffle/ruffle.js"):
        if not (directory / name).is_file():
            raise FileNotFoundError(f"Missing {name}. Prepare the offline folder first.")
    handler = functools.partial(http.server.SimpleHTTPRequestHandler, directory=str(directory))
    with http.server.ThreadingHTTPServer((HOST, PORT), handler) as server:
        print(f"Play at {URL}  (Ctrl+C to stop)", flush=True)
        if open_browser:
            webbrowser.open(URL)
        server.serve_forever()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    subcommands = parser.add_subparsers(dest="command")
    setup = subcommands.add_parser("prepare", help="download and verify the offline files")
    setup.add_argument("directory", type=Path)
    setup.add_argument("--windows", action="store_true", help="bundle a Windows x64 launcher and its Python runtime")
    launch = subcommands.add_parser("play", help="serve the prepared folder on loopback")
    launch.add_argument("--no-browser", action="store_true")
    args = parser.parse_args()
    try:
        if args.command == "prepare":
            prepare(args.directory.resolve(), args.windows)
        else:
            play(Path(__file__).resolve().parent, not getattr(args, "no_browser", False))
    except KeyboardInterrupt:
        return 0
    except (OSError, ValueError, zipfile.BadZipFile) as error:
        parser.exit(1, f"{error}\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
