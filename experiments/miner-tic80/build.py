"""Build a TIC-80 Phase 0 cartridge from the unmodified M1 Full source."""
import argparse
from pathlib import Path
import re
import struct

HERE = Path(__file__).resolve().parent
MINER = HERE.parents[1] / "0UsefulExamples/ex_quantum_miner_/ex_quantum_miner.p8"
PALETTE = bytes.fromhex(
    "000000 1d2b53 7e2553 008751 ab5236 5f574f c2c3c7 fff1e8 "
    "ff004d ffa300 ffec27 00e436 29adff 83769c ff77a8 ffccaa"
)


def convert(lua):
    # Replace the PICO math shim with native radians. Retain IBM notices.
    lua = lua[lua.index("------- microqiskit.lua"):]
    lua = lua.replace("math.randomseed(os.time())", "math.randomseed(math.floor(time())+1)")
    lua = lua.replace("!=", "~=")
    lua = re.sub(r"if \((\w+>0)\) (\w+-=1)", r"if \1 then \2 end", lua)
    lua = re.sub(r"(\w+(?:\[\w+\])?)([+-])=", r"\1=\1\2", lua)
    # P8SCII symbols become single-byte keys in the compact HUD font.
    for icon, key in zip("⬆⬇⬅➡🅾❎", "^v<>{}"):
        lua = lua.replace(icon, key)
    lua = lua.replace("\ufe0f", "")
    lua = lua.replace('text="^/e"', 'text="^"').replace('text="v/d"', 'text="v"')
    for dest, src, save in [("0x4300", "0x62c0", "true"), ("0x62c0", "0x4300", "false")]:
        call = f"memcpy({dest},{src},5312)"
        assert lua.count(call) == 1
        lua = lua.replace(call, f"cavern_cache({save})")
    return lua


def tiles(gfx):
    rows = gfx.splitlines()
    assert len(rows) == 128 and all(len(r) == 128 for r in rows)
    return bytes(int(rows[y+j][x+i:x+i+2][::-1], 16)
                 for y in range(0, 128, 8) for x in range(0, 128, 8)
                 for j in range(8) for i in range(0, 8, 2))


def chunk(kind, data):
    return struct.pack("<BHB", kind, len(data), 0) + data


def assemble():
    lua, art = MINER.read_text("utf8").split("__gfx__\n")
    data = tiles(art.split("__sfx__")[0])
    code = (HERE / "host.lua").read_text("utf8") + "\n" + convert(lua)
    return code, data


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    parser.add_argument("--smoke", action="store_true", help="append native self-test and exit")
    args = parser.parse_args()
    dest = args.output
    code, data = assemble()
    if args.smoke:
        code += "\n" + (HERE / "smoke.lua").read_text("utf8")
    src = code.encode("utf8")
    if len(src) >= 65536 or dest.suffix != ".tic":
        parser.error("Expected one code bank under 65536 bytes and a .tic output")
    dest.write_bytes(chunk(12, PALETTE) + chunk(1, data) + chunk(5, src))
    print(f"{dest}: {len(src)} source bytes, {len(data)} tile bytes")
