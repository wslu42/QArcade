"""Compose a local PICO-8 cart without changing the source or its asset bytes."""
import argparse
import hashlib
from pathlib import Path
import re

MODULES = Path(__file__).resolve().parents[1] / "modules"
HEADER = b"pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n"
SECTION = re.compile(rb"(?m)^__[a-z0-9]+__\r?$")
MARK = b"-- qarcade optional modules"


PROFILES = ("full", "lite")
# Fingerprint only the reviewed engine through simulate(), with LF endings.
# Recheck the cuts and native comparisons when upstream changes.
FULL_SHA256 = "46a2e87fd689e6a8ba5d7c9c252602035ba6ea5843bcffe19b3a27fd83d9f1fc"
ENGINE_END = re.compile(rb"(?m)^end(?=\r?$)")
# Skip Lua comments and literal text, including the multiline lesson script.
TEXT = re.compile(
    rb"""(?:--)?\[(=*)\[.*?\]\1\]|--[^\n]*|//[^\n]*|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'""",
    re.S,
)
FULL_ONLY = re.compile(
    rb"(?:[.:]\s*(?:initialize|add_circuit|r[xyz]|[yz])\s*\("
    rb"|\b(?:math\s*\.\s*(?:pi|max|cos|sin|randomseed)|os\s*\.\s*time)\b)"
)


def lite_source(source):
    """Derive Lite only from the pinned Full prefix. Preserve the entire tail."""
    end = ENGINE_END.search(source, source.find(b"function simulate "))
    if not end or hashlib.sha256(source[:end.end()].replace(b"\r\n", b"\n")).hexdigest() != FULL_SHA256:
        raise ValueError("Unrecognized MicroQiskit engine. Use Full or review the Lite recipe.")
    tail = source[end.end():]
    section = SECTION.search(tail)
    code = tail[:section.start()] if section else tail
    hit = FULL_ONLY.search(TEXT.sub(b" ", code))
    if hit:
        raise ValueError(f"Possible Full-only call {hit[0]!r}. Use --profile full.")

    # One-based inclusive spans in the fingerprinted prefix only.
    cuts = (
        (4, 5), (11, 21), (26, 26),  # unused math and seed shims
        (39, 57), (63, 65), (79, 98),  # initialize, composition and rotations
        (143, 148), (167, 172),  # init and rx dispatch
    )
    lines = source[:end.end()].splitlines(keepends=True)
    lines[148] = lines[148].replace(b"elseif", b"if")
    lines[152] = lines[152].replace(b' or gate[1]=="rx"', b"")
    for start, stop in reversed(cuts):
        del lines[start-1:stop]
    newline = b"\r\n" if lines[0].endswith(b"\r\n") else b"\n"
    note = b"-- QArcade Lite: reduced MicroQiskit API for X, H, CX and measurement."
    return note + newline + b"".join(lines) + tail


def assemble(source, selected=(), adapter=b"", native=False, *, profile="full"):
    """Preserve a headerless input byte for byte when all options are off."""
    if profile not in PROFILES:
        raise ValueError(f"Unknown engine profile {profile!r}")
    if source.startswith(b"pico-8 cartridge") or b"__lua__" in source:
        raise ValueError("Use the headerless game source")
    if MARK in source or SECTION.search(adapter):
        raise ValueError("Use an unassembled cart and a Lua-only adapter")
    if set(selected) - {"dialogue", "tutorial"}:
        raise ValueError("Unknown module")
    if b"-- requires dialogue tutorial" in adapter and set(selected) != {"dialogue", "tutorial"}:
        raise ValueError("This adapter needs --dialogue and --tutorial")
    if selected or adapter:
        section = SECTION.search(source)
        pos = section.start() if section else len(source)
        parts = [source[:pos], MARK]
        for name in ("dialogue", "tutorial"):
            if name in selected:
                parts.append((MODULES / (name + ".lua")).read_bytes())
        if adapter:
            parts.append(adapter)
        source = b"\n".join(parts + [source[pos:]])
    if profile == "lite":
        source = lite_source(source)
    return (HEADER if native else b"") + source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--profile", choices=PROFILES, default="full",
                        help="MicroQiskit engine (default full, lite for X/H/CX games)")
    parser.add_argument("--dialogue", action="store_true")
    parser.add_argument("--tutorial", action="store_true")
    parser.add_argument("--adapter", type=Path)
    parser.add_argument("--native", action="store_true")
    args = parser.parse_args()
    names = [n for n in ("dialogue", "tutorial") if getattr(args, n)]
    adapter = args.adapter.read_bytes() if args.adapter else b""
    try:
        cart = assemble(args.source.read_bytes(), names, adapter, args.native, profile=args.profile)
    except ValueError as exc:
        parser.error(str(exc))
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("xb") as out:
        out.write(cart)
    print(f"Wrote {args.output} ({len(cart)} bytes)")


if __name__ == "__main__":
    main()
