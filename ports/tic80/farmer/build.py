"""Build the TIC-80 Lua cartridge from its two source chunks."""
from pathlib import Path
from struct import pack
import sys

HERE = Path(__file__).resolve().parent


def chunk(kind, data):
    return pack("<BHB", kind, len(data), 0) + data


def build(smoke=False):
    tiles = bytes.fromhex((HERE / "tiles.hex").read_text())
    assert len(tiles) == 8192
    code = (HERE / "farmer.lua").read_text(encoding="utf-8")
    if smoke:
        code += "\n" + (HERE / "smoke.lua").read_text(encoding="utf-8")
    return chunk(17, b"") + chunk(1, tiles) + chunk(5, code.encode())


if __name__ == "__main__":
    Path(sys.argv[1]).write_bytes(build("--smoke" in sys.argv))
