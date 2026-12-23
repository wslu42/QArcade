# QArcade TIC-80 Legacy

A local build target for the unmodified PICO-8 sources. The original
[Quantum Miner experiment](../../experiments/miner-tic80/) stays frozen.
This target uses the Full MicroQiskit source in each game. Qilin includes
the M2.6.5 dialogue, tutorial and training adapter. Miner uses its M1
two-player base without the optional Academy.

## Play

Open the .tic file in TIC-80. Use the gamepad configuration for keyboard
bindings. All locations refer to the centered 128×128 game area.
The side margins are black.

| TIC gamepad | Action |
| --- | --- |
| A | Start, confirm or reveal/advance dialogue. In the Composer, release to place H. |
| B | Release to place X or cancel a restart prompt. |
| Left / Right | Select qubit. Hold B while moving to choose a CX target, release B to commit. |
| Up / Down | Run 16 shots and clear the submitted grid / clear selected qubit. Navigate menu choices. |
| X (third face button) | Qilin context menu. A selects, B or X resumes. |

Qilin starts at the menu. Training includes lessons 00–15. Practice
holds a target still. In Survival, reach four shots per desired lane and
match the entire Cluster with no extra lanes. The best score uses TIC
persistent memory, separate from PICO-8 saves. In Miner, P1 is right and
P2 left. Match the three-bit addresses to mine before time expires.

Miner uses the 16×16 Iron pickaxes from PICO-8 revision 62a9683. The
blade is steel for one address, red and pink for two (including Bell),
or gold for complementary addresses. Three or four qualifying addresses
show stationary dotted outlines. The handle shows the player color.
Scoring is immediate. Contact, sound and fracture follow after 14 display
frames. You can edit the next circuit during the swing.

Bell uses two flowing orange strands. GHZ adds a pulsing central strand
and drifting gold sparks on the link and crystals. Both ore types reflect
a moving highlight. Link paths are cached by address pair and drawn at
60 Hz without consuming simulation randomness.

Miner M1.1 sets the refill delay at removal (1, 1.5 and 2 seconds
in successive minutes). The last minute limits refills to four deposits.
Bell and GHZ independently avoid repeating their last pair when possible.

## Build and test

The separate 4Q layout study runs with
`python -B ports/tic80/build.py miner4-preview ../miner4-preview.tic`.
It displays one fixed 240×136 frame with two 4×4 composers. The left
circuit targets 0000 and 0011, the right 1100 and 0111. Both are checked
against expected counts. Nine deposits illustrate spacing only. Use
the regular `miner` target for the playable 3Q duel.

From the repository root with Python 3.10+, choose output paths outside
the checkout. These commands overwrite the named output.

```sh
python -B ports/tic80/build.py qilin ../qilin.tic
python -B ports/tic80/build.py miner ../miner.tic
python -B ports/tic80/build.py qilin ../qilin-test.tic --smoke
python -B ports/tic80/build.py miner ../miner-test.tic --smoke
```

Run the test carts in native TIC-80 with a temporary filesystem root.
Inspect stdout for PASS or FAIL. The Qilin probe uses simulated controller
input, traces indexed frames, checks the simulator and state transitions,
and uses a dedicated test save ID. The Miner probe reuses Phase 0 tests.
The studio may remain open after the cart exits. Keep probes and release
carts separate. Test without probes for hands-on acceptance.

## Compatibility boundary

* build.py translates the observed source dialect and serializes TIC
  chunks. It protects literals and course data, converts button glyphs,
  pads missing GFX rows and preserves 16-wide tile indices. It targets
  these two inputs only. Preserve the original resources in source even
  where the games do not access maps, labels or flags at runtime.
* host.lua implements compact glyphs, 16-color remaps, tile rendering,
  clipped scaled strips, gamepad edges and a 30 Hz update inside 60 Hz TIC.
  miner.lua handles the M1 terrain cache and 60 Hz cosmetic frames.
  iron.gfx supplies tile rows 48–63 and 96–127. iron_smoke.lua exercises
  both players, fracture cleanup, simultaneous claims and rapid submissions.
* audio.lua synthesizes waves from the games' note data and loops Qilin
  pattern 2, with a music fade and foreground effects. Timbre, envelopes,
  channel arbitration and timing are approximations. The compact font,
  random sequences and floating point motion may differ from PICO-8.

Local review only. Retain [notices](../../NOTICE), [license map](../../LICENSE),
[Qilin provenance](../../0UsefulExamples/ex_qilin_remastered_/LICENSE_SCOPE.md)
and [framework terms](../../0UsefulExamples/qilin-game-framework/LICENSE_SCOPE.md).
No commercial clearance is implied.
