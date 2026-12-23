"""Build a QArcade Legacy TIC cartridge without editing the PICO-8 sources."""
import argparse
from pathlib import Path
import math
import sys
import re
import struct

HERE = Path(__file__).resolve().parent
MINER = HERE.parents[1] / "experiments/miner-tic80/miner_m1.p8"
PALETTE = bytes.fromhex(
    "000000 1d2b53 7e2553 008751 ab5236 5f574f c2c3c7 fff1e8 "
    "ff004d ffa300 ffec27 00e436 29adff 83769c ff77a8 ffccaa"
)


EXAMPLES = HERE.parents[1] / "0UsefulExamples"
FRAMEWORK = EXAMPLES / "qilin-game-framework"
QILIN = EXAMPLES / "ex_qilin_remastered_"
sys.path.insert(0, str(FRAMEWORK / "tools"))
from assemble_modules import assemble

# Protect strings (including the course table) and line comments during rewrites.
LITERAL = re.compile(r"""--[^\n]*|\[\[.*?\]\]|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'""", re.S)


def convert(lua):
    lua = lua[lua.index("------- microqiskit.lua"):]
    literals = []

    def stash(m):
        literals.append(m[0])
        return f"@{len(literals)-1}@"

    lua = LITERAL.sub(stash, lua)
    lua = lua.replace("math.randomseed(os.time())", "math.randomseed(math.floor(time())+1)")
    lua = lua.replace("!=", "~=").replace("\\", "//")
    lua = re.sub(r"if \((\w+>0)\) (\w+-=1)", r"if \1 then \2 end", lua)
    # Current sources use single-line RHS expressions and simple lvalues.
    lua = re.sub(r"([\w.]+(?:\[\w+\])?)([+-]|\.\.)=(.+?)(?= else | end\b|$)",
                 r"\1=\1\2(\3)", lua, flags=re.M)
    if re.search(r"\.\.=|[+\-*/]=|!=", lua):
        raise ValueError("unhandled PICO-8 assignment")
    lua = re.sub(r"@(\d+)@", lambda m: literals[int(m[1])], lua)
    for icon, key in zip("⬆⬇⬅➡🅾❎", "^~$@{}"):
        lua = lua.replace(icon, key)
    return lua.replace("\ufe0f", "")


def miner_source(lua):
    lua = lua.replace('text="^/e"', 'text="^"').replace('text="~/d"', 'text="~"')
    for dest, src, save in [("0x4300", "0x62c0", "true"), ("0x62c0", "0x4300", "false")]:
        call = f"memcpy({dest},{src},5312)"
        assert lua.count(call) == 1
        lua = lua.replace(call, f"cavern_cache({save})")
    # Hook the duel only. Scoring and ore respawn stay in M1.
    # Replace both old under-bed markers with the animated picks.
    start = lua.index("   for a in all(f.hits) do", lua.index("function hud()"))
    end = lua.index("   end\n", start)
    lua = lua[:start] + lua[end + len("   end\n"):]
    hooks = {
        "flashes={}": "flashes={} reset_iron() previous={}",
        "local options={}": "local options,backup={}",
        "add(options,{a,b})": (
            "if previous[kind]==a*8+b then backup={a,b} "
            "else add(options,{a,b}) end"
        ),
        "if #options==0 then return false end\n local pair=rnd(options)": (
            "local pair=#options>0 and rnd(options) or backup\n"
            " if not pair then return false end\n"
            " if kind>=4 then previous[kind]=pair[1]*8+pair[2] end"
        ),
        "if tier>rare then": (
            "if tier==6 then limit=min(limit,4) end\n if tier>rare then"
        ),
        "add(pending,tick+30)": "add(pending,tick+30+15*(tick//1800))",
        "sfx(({[0]=0,[1]=1,[2]=2,[4]=3,[6]=4})[points],p-1)":
            "iron_swing(p,hits,points)",
        "ores[a]=nil": "if claims[a] then fracture(a,m) end ores[a]=nil",
        "local size=m.kind<4 and 18 or m.kind==4 and 20 or 24":
            "local size=m.kind<4 and 22 or 24",
        "field()\n hud()": "field()\n draw_iron(0)\n hud()",
    }
    for old, new in hooks.items():
        if lua.count(old) != 1:
            raise ValueError(f"expected one Miner hook: {old}")
        lua = lua.replace(old, new)
    # Replace the old field link renderer, keeping the game rules intact.
    lua = lua[:lua.index("function strand(")] + lua[lua.index("function field()"):]
    start = lua.index("   if m.kind>=4 then", lua.index("function field()"))
    lua = lua[:start] + lua[lua.index("   -- Ordinary", start):]
    lua = lua.replace("cavern_cache(false)\n local first", "cavern_cache(false)")
    end = lua.index("\nend\n", lua.index("function field()"))
    lua = lua[:end] + "\n resonance()" + lua[end:]
    return (HERE / "miner.lua").read_text("utf8") + "\n" + lua


def iron_tiles(gfx, four=False):
    # Team-neutral 16x16 PICO poses from 62a9683, plus the dotted ghost.
    rows = gfx.strip().splitlines()
    rows += ["0"*128] * (128-len(rows))
    art = (HERE / "iron.gfx").read_text("ascii").splitlines()
    for y, row in zip([*range(48, 64), *range(96, 128)], art, strict=True):
        if rows[y].strip("0"):
            raise ValueError(f"Miner tile overlap on row {y}")
        rows[y] = row
    if four:
        violet = (HERE / "ghz4.gfx").read_text("ascii").splitlines()
        for y, row in zip(range(24, 48), violet, strict=True):
            if len(row) != 24 or rows[y][24:48].strip("0"):
                raise ValueError(f"Invalid GHZ-4 tile row {y}")
            rows[y] = rows[y][:24] + row + rows[y][48:]
    return "\n".join(rows)


def tiles(gfx):
    rows = gfx.strip().splitlines()
    rows += ['0'*128] * (128-len(rows))
    assert len(rows) == 128 and all(len(r) == 128 for r in rows)
    return bytes(int(rows[y+j][x+i:x+i+2][::-1], 16)
                 for y in range(0, 128, 8) for x in range(0, 128, 8)
                 for j in range(8) for i in range(0, 8, 2))


def chunk(kind, data):
    return struct.pack("<BHB", kind, len(data), 0) + data


def audio(resources):
    waves = [[] for _ in range(8)]
    for i in range(32):
        x = i/32
        samples = (1-abs(2*x-1), min(x*1.3, (1-x)*4), x, x < .5, x < .25,
                   .5+.3*math.sin(6.28*x)+.2*math.sin(12.56*x), 0,
                   .5+.25*math.sin(6.28*x)+.25*math.sin(18.85*x))
        for row, sample in zip(waves, samples):
            value = round(15*sample)
            if i%2:
                row[-1] += value*16
            else:
                row.append(value)
    lines = resources["sfx"].strip().splitlines()
    assert all(re.fullmatch("[0-9a-fA-F]{168,}", s) for s in lines)
    songs = [list(bytes.fromhex(line)[1:]) for line in resources.get("music", "").splitlines() if line]
    def table(rows):
        return str(rows).replace("[", "{").replace("]", "}")
    return f"local notes,waves,patterns={table(lines)},{table(waves)},{table(songs)}"


def build(game, smoke=False):
    if game == "qilin":
        raw = assemble((QILIN / "ex_qilin_remastered.p8").read_bytes(),
                       ("dialogue", "tutorial"), (QILIN / "training.lua").read_bytes(),
                       profile="full").decode("utf8")
        name, save = "Qilin Remastered", "qilin_remastered_3qv_m1"
        probe = HERE / "qilin_smoke.lua"
    else:
        raw = MINER.read_text("utf8")
        name, save = "Quantum Miner", "quantum_miner_m1"
        probe = HERE.parents[1] / "experiments/miner-tic80/smoke.lua"
    if game == "miner4":
        name, save = "Quantum Miner 4Q", "quantum_miner_4q"
        probe = HERE / "miner4_smoke.lua"
    lua, *parts = re.split(r"^__(\w+)__\r?\n", raw, flags=re.M)
    resources = dict(zip(parts[::2], parts[1::2]))
    source = convert(lua)
    namespace = save + ("_smoke" if smoke else "")
    header = f'-- title: {name}\n-- script: lua\n-- saveid: {namespace}\nlocal save_name="{save}"'
    blocks = [header, audio(resources), (HERE/"audio.lua").read_text("utf8"),
              (HERE/"host.lua").read_text("utf8")]
    if game == "miner4":
        # Reuse the simulator, input handler and composer, not M1's 3Q rules.
        controller = source[:source.index("function draw_key_hint()")]
        blocks.extend([(HERE/"miner.lua").read_text("utf8"), controller,
                       (HERE/"miner4.lua").read_text("utf8")])
    else:
        blocks.append(miner_source(source) if game == "miner" else source)
    if game in ("miner", "miner4"):
        resources["gfx"] = iron_tiles(resources["gfx"], game == "miner4")
    if smoke:
        test = probe.read_text("utf8")
        if game == "miner":
            blocks.append((HERE/"iron_smoke.lua").read_text("utf8"))
            assert test.count('trace("PASS")') == 1
            test = test.replace('trace("PASS")', 'check_iron() trace("PASS")')
        blocks.append(test)
    return "\n".join(blocks), tiles(resources["gfx"])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", choices=["qilin", "miner", "miner4", "miner4-preview"])
    parser.add_argument("output", type=Path)
    parser.add_argument("--smoke", action="store_true", help="append native self-test and exit")
    parser.add_argument("--web", action="store_true", help="add the 4Q web keyboard adapter")
    args = parser.parse_args()
    dest = args.output
    if args.game == "miner4-preview":
        if args.smoke:
            parser.error("The 4Q layout preview has no game loop")
        code, data = build("miner", False)
        code = code.replace("quantum_miner_m1", "quantum_miner_4q_preview")
        code += "\n" + (HERE / "miner4_preview.lua").read_text("utf8")
    else:
        code, data = build(args.game, args.smoke)
    if args.web:
        if args.game != "miner4" or args.smoke:
            parser.error("--web requires the playable miner4 target")
        adapter = (HERE / "miner4_web.lua").read_text("utf8")
        code = code.replace("local held,pressed", adapter + "\nlocal held,pressed", 1)
    src = code.encode("utf8")
    if len(src) >= 65536 or dest.suffix != ".tic":
        parser.error("Expected one code bank under 65536 bytes and a .tic output")
    palette = PALETTE
    if args.game == "miner4":
        # Green is a remapped team mask on pickaxes. Use its RGB slot for violet.
        palette = PALETTE[:9] + bytes.fromhex("a05bff") + PALETTE[12:]
    dest.write_bytes(chunk(12, palette) + chunk(1, data) + chunk(5, src))
    print(f"{dest}: {len(src)} source bytes, {len(data)} tile bytes")
