"""Compose a local PICO-8 cart without changing the source or its asset bytes."""
import argparse
from pathlib import Path
import re

MODULES = Path(__file__).resolve().parents[1] / "modules"
HEADER = b"pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n"
SECTION = re.compile(rb"(?m)^__[a-z0-9]+__\r?$")
MARK = b"-- qarcade optional modules"


def assemble(source, selected=(), adapter=b"", native=False):
    """Preserve a headerless input byte for byte when all options are off."""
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
    return (HEADER if native else b"") + source


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--dialogue", action="store_true")
    parser.add_argument("--tutorial", action="store_true")
    parser.add_argument("--adapter", type=Path)
    parser.add_argument("--native", action="store_true")
    args = parser.parse_args()
    names = [n for n in ("dialogue", "tutorial") if getattr(args, n)]
    adapter = args.adapter.read_bytes() if args.adapter else b""
    try:
        cart = assemble(args.source.read_bytes(), names, adapter, args.native)
    except ValueError as exc:
        parser.error(str(exc))
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.output.open("xb") as out:
        out.write(cart)
    print(f"Wrote {args.output} ({len(cart)} bytes)")


if __name__ == "__main__":
    main()
