# Quantum Miner on TIC-80 · Phase 0

The adjacent `miner_m1.p8` is the unmodified source from a9a8e48,
including its original notices. Both TIC-80 builders depend on that
specific controller and tile layout. The current PICO-8 game lives in
[`ex_quantum_miner_`](../../0UsefulExamples/ex_quantum_miner_/README.md#english).

Build from this checkout with Python 3.10+ and a writable output directory.
From the repository root, run

```sh
python experiments/miner-tic80/build.py ../miner.tic
```

Open the resulting cart with TIC-80 (tested on Windows 0.90.1723).
Press gamepad A to start. P1 is on the right and P2 on the left.
Use TIC's gamepad configuration for local keyboard bindings.

| Input | Action |
| --- | --- |
| Left / right | Select a qubit |
| A / B | Release to place H / X |
| Hold B, move left or right, release B | CX from the original column to the chosen target |
| Up | Submit 16 shots and clear the circuit |
| Down | Clear the selected qubit |

Match the three bars (q2 q1 q0) under a deposit. Four shots at the same
address count as a hit. Score a single sapphire or ruby for 1, two rubies
for 2, Bell for 4 or GHZ for 6. Highest score after 180 seconds wins.

The builder reads the unmodified M1 base cart, including the Full MicroQiskit
source and its IBM notice. It converts only the PICO dialect used here and
packs the original sheet as TIC tiles. The Lua host centers the 128×128
scene at (56,4), uses the PICO-8 palette and caches terrain in unused map
RAM at 0x8000. Two 60 Hz input samples feed each 30 Hz game step.
The font is an approximation. Random terrain details and shot sequences
can differ. This experiment omits Academy and audio.

## Native smoke test

```sh
python experiments/miner-tic80/build.py --smoke ../miner-test.tic
tic80 ../miner-test.tic --skip --nosound
```

The test cart drives both controllers with simulated input, checks the
Composer, expected counts and 16-shot samples for X, H, Bell and GHZ,
palette, border, scoring, timeout and replay. It traces framebuffer rows
and PASS or FAIL before exiting. Use the ordinary build for play.

This local experiment retains the source game's ownership boundaries.
See the root LICENSE and NOTICE and the framework LICENSE_SCOPE.md.
Keep generated cartridges outside the checkout.
