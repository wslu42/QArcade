"""Measure PICO-8 tokens on disposable copies using the installed INFO display."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from assemble_modules import HEADER, PROFILES, assemble

# No game callbacks run. Subtract the exact same probe on an empty cartridge.
PROBE = b"""cls()
info()
print("0123456789",0,42,7)
local s=""
for y=0,47 do
 for x=0,127 do
  s..=pget(x,y)>0 and "#" or " "
 end
 s..="\\n"
end
printh(s,"pixels.txt",true)
exit()
"""


def tokens(executable, source):
    with tempfile.TemporaryDirectory() as tmp:
        cart = Path(tmp, "meter.p8")
        cart.write_bytes(HEADER + PROBE + source)
        subprocess.run([executable, "-home", tmp, "-root_path", tmp, "-x", cart.name],
                       cwd=tmp, check=True, timeout=15, capture_output=True)
        rows = Path(tmp, "pixels.txt").read_text().splitlines()

    def glyph(x, y):
        return "".join(row[x:x+3] for row in rows[y:y+5])

    digits = {glyph(i*4, 42): str(i) for i in range(10)}
    digits[" " * 15] = " "
    line = "".join(digits.get(glyph(x, 6), "/") for x in range(48, 128, 4))
    used, separator, limit = line.partition("/")
    if not separator or limit.strip() != "8192" or not used.strip().isdigit():
        raise ValueError(f"Unsupported INFO layout {line!r}")
    return int(used)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("pico8", type=Path)
    parser.add_argument("source", type=Path)
    parser.add_argument("--adapter", type=Path)
    parser.add_argument("--profile", choices=PROFILES, default="full")
    parser.add_argument("--limit", type=int, default=8192)
    args = parser.parse_args()
    exe = args.pico8.resolve()
    base = args.source.read_bytes()
    adapter = args.adapter.read_bytes() if args.adapter else b""
    try:
        core_cart = assemble(base, profile=args.profile)
        final = assemble(base, ["dialogue", "tutorial"], adapter, profile=args.profile)
    except ValueError as exc:
        parser.error(str(exc))
    print(f"profile {args.profile}")
    overhead = tokens(exe, b"")
    core = tokens(exe, core_cart) - overhead
    print(f"core {core}")
    if args.profile == "full" and core_cart != base:
        raise SystemExit("Core must be byte-identical")
    for names in (["dialogue"], ["tutorial"], ["dialogue", "tutorial"]):
        cart = assemble(base, names, profile=args.profile)
        total = tokens(exe, cart) - overhead
        print(f"{'+'.join(names)} {total} (+{total-core})")
    if args.adapter:
        cart = final
        total = tokens(exe, cart) - overhead
        print(f"with adapter {total} ({8192-total} free)")
    if total > args.limit:
        raise SystemExit(f"Exceeded {args.limit} tokens")


if __name__ == "__main__":
    main()
