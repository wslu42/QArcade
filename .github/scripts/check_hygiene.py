"""Check the staged repository snapshot without executing game code."""

from pathlib import PurePosixPath
import subprocess
import sys

MIRROR = "0UsefulExamples/qilin-game-framework/reference/qilin.p8"
LOCAL_DIRS = {".venv", "__pycache__", ".pytest_cache", ".qilin-cache"}


def check(paths, read):
    """Yield actionable errors for an index and its blob reader."""
    examples = set()
    for path in sorted(paths):
        file = PurePosixPath(path)
        name = file.name.lower()
        if (
            LOCAL_DIRS.intersection(file.parts[:-1])
            or name.endswith((".pyc", ".pyo", ".p8.png"))
            or (file.name.startswith("PLAY_") and name.endswith(".p8"))
            or (name.startswith(".env.") and name not in {".env.example", ".env.sample"})
            or name == ".env"
        ):
            yield f"{path}: remove local artifact from the index"
        if not name.endswith(".p8") or path == MIRROR:
            continue
        if len(file.parts) >= 3 and file.parts[0] == "0UsefulExamples":
            folder = file.parts[1]
            if folder.startswith("ex_") or folder == "photon_runner":
                examples.add(f"0UsefulExamples/{folder}/README.md")
        source = read(path).removeprefix(b"\xef\xbb\xbf").strip()
        if not source:
            yield f"{path}: empty cartridge source"
        elif any(
            line.strip().lower() == b"__lua__"
            or line.lstrip().lower().startswith((b"pico-8 cartridge", b"version "))
            for line in source.splitlines()
        ):
            yield f"{path}: remove the native PICO-8 envelope from repository source"
    for path in sorted(examples):
        if path not in paths or not read(path).strip():
            yield f"{path}: add a player-facing README for this example"


def main():
    # Read the index, including staged changes and excluding unstaged edits.
    listing = subprocess.check_output(["git", "ls-files", "-z"])
    paths = {p.decode("utf-8", "surrogateescape") for p in listing.split(b"\0") if p}

    def read(path):
        return subprocess.check_output(["git", "show", ":" + path])

    errors = list(check(paths, read))
    for error in errors:
        print(error, file=sys.stderr)
    print(f"Checked {len(paths)} tracked paths, {len(errors)} errors")
    return int(bool(errors))


if __name__ == "__main__":
    sys.exit(main())
