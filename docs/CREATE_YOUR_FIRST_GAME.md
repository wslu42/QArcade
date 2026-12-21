# Create your first game · Signal Garden

Build a local two-level puzzle. The player first lights one address, then
splits the signal between two addresses. You only change the level data.
The controller, measurement, scoring and completion screen already exist.

## 1. Choose a base

Complete [setup](GETTING_STARTED.md) and read the [framework agent instructions](../0UsefulExamples/qilin-game-framework/AGENTS.md).
For a contribution, agree on scope and [create a branch](GAME_CONTRIBUTION_GUIDE.md)
before editing. For private work, keep the prototype local.

| Authoritative file in [framework](../0UsefulExamples/qilin-game-framework/framework/) | Pick it for |
| --- | --- |
| `qilin_game_framework_3Qv.p8` | Eight addresses, five vertical depths. Use this one here. |
| `qilin_game_framework_4Qv.p8` | Sixteen addresses, five vertical depths. Framework default. |
| `qilin_game_framework_4Qh.p8` | Four qubits with four horizontal depths and rotated directions. |
| `qilin_game_framework_3Qv_pvp.p8` | Two independent three-qubit, three-depth controllers. |

The suffix describes circuit orientation. Playfield shape is a separate
decision. Follow the [layout contract](../0UsefulExamples/qilin-game-framework/docs/QILIN_LAYOUT_CONTRACT.md)
and [input matrix](../0UsefulExamples/qilin-game-framework/docs/QILIN_RESERVED_INPUT_MATRIX.md).
Use the [design brief](../templates/game/GAME_DESIGN_BRIEF.md) to decide
what a player should see after pressing Run.

## 2. Copy one cartridge

From the root, run this once. It stops if the directory already exists.

```sh
python -c "from pathlib import Path; from shutil import copyfile; d=Path('0UsefulExamples/ex_signal_garden_'); d.mkdir(); copyfile(d.parent/'qilin-game-framework/framework/qilin_game_framework_3Qv.p8',d/'ex_signal_garden.p8'); copyfile('templates/game/README.md',d/'README.md')"
```

Edit only the new copy. Replace the **entire** `levels={...}` table just
above `function load_level` with the following Lua. Leave the simulator,
controller and any asset sections intact.

```lua
levels={
  {
    name="1 seed",
    target={ ["001"]=16 },
    pass=16,
    hint="x on right",
    lesson="one light"
  },
  {
    name="2 bloom",
    target={ ["000"]=8, ["001"]=8 },
    pass=11,
    hint="h on right",
    lesson="two lights"
  }
}
```

Each target sums to 16 shots. The address order is q2 q1 q0. The first
level demands all shots at 001. The second accepts a range of sampled
splits around 8 and 8. Its pass score is 11 out of 16. The framework
computes the score from the difference between the full histograms.

## 3. Play and verify

From the root, export your local copy using the same envelope as in setup.

```sh
python -c "from pathlib import Path; p=Path('0UsefulExamples/ex_signal_garden_/ex_signal_garden.p8'); out=Path('PLAY_signal_garden.p8'); f=out.open('xb'); f.write(b'pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n'+p.read_bytes()); f.close()"
pico8 -run PLAY_signal_garden.p8
```

1. Run the empty grid with Up. A result of 000 should fail Seed.
2. Release Up. Tap and release X on the rightmost qubit. Run again.
   Expect 16 at 001. On the pass screen, press Up to advance and release it.
3. On Bloom, tap and release O for H on the rightmost qubit. Run.
   Only 000 and 001 should occur. If the sampled split misses the threshold,
   retry with the same circuit. Do not append a second H.
4. Press Up after passing Bloom. Check completion, then confirm with O to
   restart. Verify that holding the confirmation does not add a gate.

For a static layout check, run this inside the framework directory using
the environment from setup. The output goes into the ignored local cache.

```sh
cd 0UsefulExamples/qilin-game-framework
python -c "from pathlib import Path; Path('.qilin-cache/garden').mkdir(parents=True,exist_ok=True)"
python tools/render_preview_guided.py ../ex_signal_garden_/ex_signal_garden.p8 -o .qilin-cache/garden/guided.png --native-output .qilin-cache/garden/grid.png --metadata-output .qilin-cache/garden/layout.json --force
cd ../..
```

Inspect the PNG for clipping. The renderer does not execute arbitrary game
logic. See the [preview workflow](../0UsefulExamples/qilin-game-framework/docs/QILIN_AGENT_PREVIEW_WORKFLOW.md).

## 4. Make it yours

Change one rule at a time. For a real-time variation, decide whether gates
keep advancing the world, how long a measured route persists, and what an
empty result does. Test both a successful and a failed run. Record your
choices in the player README. Consult the [designer guide](../0UsefulExamples/qilin-game-framework/docs/QILIN_GAME_DESIGNER_GUIDE.md)
before replacing the demonstration loop.

This exercise retains demo code for local study. Before sharing, replace
reserved content or obtain permission and check the [license guide](GAME_LICENSE_GUIDE.md).
Do not submit an unedited framework copy or placeholder files.
