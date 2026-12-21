# Qilin Remastered · Survival

Stop descending formations before they reach the eight binary addresses.
Each matching formation scores one kill. Misses accumulate, and the game
continues as the enemies speed up. Beat your saved best across runs.

## Play

Use the PICO-8 buttons. The selected column starts on the right, at the
least significant bit. The character marks the selected column. Build
from the bottom row up to three depths. The right sidebar shows the
controls and temporarily displays feedback above the grid.

| Input | Action |
| --- | --- |
| Left / Right | Select a qubit |
| Tap X / O | Append X / H on release |
| Hold X, then Left / Right | Cycle the CNOT target. Release X to commit, or return to the control to cancel |
| Up | Sample, fire once and clear the grid while keeping the cursor |
| Down | Clear the selected qubit |
| O + X | Reserved |
| Pause menu | Restart (O confirms, X cancels), or change enemy family and start a new run |

## Aim

Read the lanes from **111** on the left to **000** on the right.
Each group of three bars is one address. A tall bar means 1 and a
short bar means 0. The brighter bottom row repeats the same addresses.
Up alone hits 000. Tap X on the starting column and fire for 001.
For a linked 000 and 011 pair, tap O, hold X, tap Left, release X and fire.

Each run takes 16 samples. Every address with four or more samples gets
a laser. A formation must match the entire set of active lanes exactly.
One shot can destroy several identical formations. Hits resolve instantly.
The laser and the six-frame bursts are visual effects only. If no lane qualifies,
the shot produces no beam. Sampling can change the outcome even when you
repeat the same circuit.

The game starts in mixed Survival. The pause menu also offers single,
Hada, Bell, GHZ and random-pair practice families. Changing family resets
the current score. The best score is shared across families.

## Reading a shot

- HIT +N means an exact match. Beams stop at the farthest matching formation.
  Each hit flashes white for three frames before bursting.
- PARTIAL means one end of a linked pair was addressed. The beam stops at the
  struck end. A pulse travels along the link to the yellow endpoint and back.
  Both ends must be hit in the same run.
- EXTRA means a whole formation was covered along with unwanted lanes.
  All beams go dim, reach at most 44 pixels and blink together. Remove the extra lanes.
- MISS means no overlap. NO BEAM means no address reached four samples.

A hit takes priority over mismatch effects. Without a hit, EXTRA takes
priority in the text, and other partially covered pairs can still pulse.
Missed counts formations that escape, not shots that miss.

## Cartridge

This example uses the QArcade single-player 3Qv Controller and embedded
MicroQiskit. Art, label, map, flags, sounds, music and formation patterns
come from the [original Qilin](https://github.com/wslu42/qilin).
The repository source is headerless. For native play, use the separate
PICO-8 export or prepend the standard PICO-8 header, version 32 and
the Lua section marker to a local copy.

## Credits and reuse

See [license scope and sources](LICENSE_SCOPE.md) and [notices](NOTICE) for
original Qilin assets, framework changes, MicroQiskit and AI assistance.
The game includes components with different reuse terms.
