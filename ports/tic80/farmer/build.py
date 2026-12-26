"""Build the TIC-80 Lua cartridge from Lua, graphics and audio assets."""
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
    score = (HERE / "score.lua").read_text(encoding="utf-8")
    code = code.replace("-- INCLUDE SCORE", score)
    audio = bytes.fromhex((HERE / "audio.hex").read_text())
    assert len(audio) == 8 * (16 + 66)
    if smoke:
        code += "\n" + (HERE / "smoke.lua").read_text(encoding="utf-8")
    cart = chunk(17, b"") + chunk(1, tiles)
    cart += chunk(10, audio[:128]) + chunk(9, audio[128:])
    data = code.encode()
    # TIC-80 joins code banks in descending order. Split on a complete line.
    if len(data) >= 65536:
        cut = data.rindex(b"\n", 0, 60000) + 1
        cart += chunk(5 | (1 << 5), data[:cut])
        data = data[cut:]
    return cart + chunk(5, data)


if __name__ == "__main__":
    Path(sys.argv[1]).write_bytes(build("--smoke" in sys.argv))
