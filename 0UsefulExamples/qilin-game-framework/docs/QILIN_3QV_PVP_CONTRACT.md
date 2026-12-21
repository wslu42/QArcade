# Qilin 3Qv PVP Contract

## Status and source

The maintained two-player specialization is:

```text
framework/qilin_game_framework_3Qv_pvp.p8
```

It is derived from the vertical 3Q Controller but is not the default framework
source of truth. `qilin_game_framework_4Qv.p8` remains the canonical starting
point for ordinary single-player games. Use the PVP cartridge when two players
need independent quantum Controllers on one screen.

## Screen allocation

PVP replaces the single-player lower-band composition with a symmetric
three-block control band:

| Block | Origin | Size | Inclusive bounds |
|---|---:|---:|---:|
| Response | `(0,0)` | `128 x 94` | `x=0..127, y=0..93` |
| P2 Controller | `(0,94)` | `29 x 34` | `x=0..28, y=94..127` |
| Key Map | `(29,94)` | `70 x 34` | `x=29..98, y=94..127` |
| P1 Controller | `(99,94)` | `29 x 34` | `x=99..127, y=94..127` |

The widths sum exactly to 128 pixels. Mission and Operation Feedback tables
remain in the cartridge only as inherited compatibility metadata; `_draw()`
does not render them. Their former screen area belongs to the taller Response.

## Controller geometry

Both players have three qubits and three circuit depths. Cells occupy `7 x 7`
visible pixels on an 8-pixel pitch. The source layout records the inclusive
cell extent as `cell_w=6` and `cell_h=6`.

- P2 uses `layout.controller_left`, `anchor="bottom_left"`, and
  `player="p2"`. Its Depth Index is on the far left.
- P1 uses `layout.controller`, `anchor="bottom_right"`, and `player="p1"`.
  Its Depth Index is on the far right.
- Qubit Index and the pixel-caret Qubit Selector sit below each grid.
- Mirroring changes the label side, not internal qubit meaning or circuit
  compilation order.
- Both cursors initialize to internal `q0`.

The P2 bottom-left anchor is an explicit PVP exception. The maintained
single-player Controllers continue to use the canonical bottom-right anchor.

## Player state and input

The cartridge keeps independent Controller state for each player, including
grid, cursor, fresh/blocked feedback, held-button history, and pending X/H/CX
state. It activates the relevant player state before updating or drawing that
Controller.

- P1 reads `btn/btnp(button,0)`.
- P2 reads `btn/btnp(button,1)`.
- Run and Clear act on the active player's circuit.
- A run updates the shared Response with the most recently measured circuit.
- Shared completion, modal, chord, and release-handoff ownership must consume
  both players and wait until every standard button is released.

The portable cartridge API remains the six PICO-8 buttons. Keyboard choices
belong to PICO-8 `KEYCONFIG`, not hard-coded raw keyboard reads.

## PVP Key Map

The center Key Map is a three-row, stacked layout and reuses the same code-drawn
gate symbols as the Controllers:

1. Run and clear use Up and Down (E and D for P2).
2. X and O place X and H respectively. The web export also shows key hints.
3. Hold X and select a target for CNOT.

On the web P2 sits left (S/F select, E run, D clear, Q for H, W for X).
P1 sits right (arrows, N/M or Z/X for H/X). Only play/pvp/keyboard.js
swaps physical Q and W in the browser. Stock native P2 uses W for H and
Q for X. KEYCONFIG overrides can differ. Player indices and gamepads stay
unchanged. The separate Quantum Pong NPC match retains its own layout.

## Preview and verification

The fallback renderer recognizes both Controller tables, reconstructs the
mirrored P2 Controller, clears the obsolete single-player lower band, and
draws the PVP Key Map from layout data. Guided preview labels are
`controller p2`, `key map`, `controller p1`, and `response`.

At the current development checkpoint, `RENDER_PNG.bat` and
`WATCH_PREVIEW.bat` track `qilin_game_framework_3Qv_pvp.p8`. This is a preview
target choice, not a change to the default 4Qv source-of-truth designation.

After layout or input changes:

1. render both guided and native-size PNGs;
2. inspect both Controller edges and all three Key Map rows;
3. run `python -m unittest discover -s tests -v`;
4. verify two-player timing in native PICO-8 when available.
