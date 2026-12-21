# Getting started with QArcade

Choose a route. You can study or play locally without publishing a branch.
Read the [license map](../LICENSE) and [game license guide](GAME_LICENSE_GUIDE.md)
before reusing or sharing any material.

## Get a checkout

For local exploration, download the source or clone the canonical repository.
Run the following in a terminal with Git installed.

```sh
git clone https://github.com/wslu42/QArcade.git
cd QArcade
git remote -v
git status -sb
```

If you intend to contribute from a fork, use the [fork setup](GAME_CONTRIBUTION_GUIDE.md)
instead. Start with an empty destination. Keep personal material out of
public forks until you have permission to publish it.

## Try Photon Runner

You need a local installation of [PICO-8](https://www.lexaloffle.com/pico-8.php)
for native play. The game runs without Python or a quantum cloud account.
Python 3.11 is used below to assemble a local copy. Run commands from the
repository root. On Windows, substitute `py -3.11` for `python` if necessary.

The maintained game sources omit the native cartridge header. Open an
exported **PLAY_** copy in PICO-8. Pasting a whole source with graphics into
the Lua editor can produce a syntax error at `__gfx__`.

```sh
python -c "from pathlib import Path; p=Path('0UsefulExamples/photon_runner/photon_runner.p8'); out=Path('PLAY_photon_runner.p8'); f=out.open('xb'); f.write(b'pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n'+p.read_bytes()); f.close()"
pico8 -run PLAY_photon_runner.p8
```

If PICO-8 is outside PATH, open the export with your installed executable.
The command uses the version 32 envelope used in this walkthrough and
refuses to overwrite an existing copy. Choose another output name starting
with `PLAY_` for another build. Do not prepend a second header to a native
cartridge. Edit the source, then rebuild. Keep exports local.

Start with an empty circuit and press Up. Next tap and release X on the
rightmost qubit, then press Up again. Watch the active route change from
000 to 001. Try O instead of X on a fresh grid and compare repeated runs.
The sampled counts can vary. Read the [controls and objectives](../0UsefulExamples/photon_runner/README.md)
for blockers, shields and CNOT selection.

## Pick a starting point

| Question | Example to inspect | What to look for |
| --- | --- | --- |
| What persists between runs? | [Photon Runner](../0UsefulExamples/photon_runner/photon_runner.p8) | In `project_circuit`, a stable projection replaces the routes. An unstable one keeps the previous routes. |
| What happens once per run? | [Qilin Remastered](../0UsefulExamples/ex_qilin_remastered_/README.md) | An exact match scores once. An unstable shot produces no beam. |
| How do I fit sixteen states? | [Quantum Orchard](../0UsefulExamples/ex_quantum_orchard_/README.md) | Four-qubit layout and feedback. |
| How do two players share the screen? | [Quantum Pong](../0UsefulExamples/ex_qpong_pvp_/README.md) | Independent input and controller areas. |

## Prepare to create

Use Python 3.11 in a virtual environment. From the root run
`python -m venv .venv`. Activate it with `source .venv/bin/activate`
in Bash or `.\.venv\Scripts\Activate.ps1` in PowerShell.
Follow the [framework setup](../0UsefulExamples/qilin-game-framework/README.md)
and run these commands in the activated environment.

```sh
cd 0UsefulExamples/qilin-game-framework
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
cd ../..
```

A passing suite checks the shared framework. It cannot tell you if your
game is fun or if the native cartridge loads. If you have no PICO-8 runtime,
use the preview workflow and disclose the native validation gap.

Continue to [your first game](CREATE_YOUR_FIRST_GAME.md) or
[working with an AI agent](AI_COLLABORATION_GUIDE.md).
