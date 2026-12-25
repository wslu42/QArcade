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
    cart = chunk(17, b"") + chunk(1, tiles)
    data = code.encode()
    # TIC-80 joins code banks in descending order. Keep the release single-bank.
    if smoke and len(data) >= 65536:
        cut = data.rindex(b"\n", 0, 60000) + 1
        cart += chunk(5 | (1 << 5), data[:cut])
        data = data[cut:]
    return cart + chunk(5, data)


if __name__ == "__main__":
    Path(sys.argv[1]).write_bytes(build("--smoke" in sys.argv))
