# Source scope for Qilin Remastered M2.6.5 Lite

See [web notices](../NOTICE.txt) for the browser export. This build uses MicroQiskit Lite assembled from Full with the dialogue and tutorial modules.

This example combines material with different terms. Read the repository
[license map](../../LICENSE), [NOTICE](../../NOTICE) and
[examples policy](../../0UsefulExamples/LICENSE_SCOPE.md). No single license covers the cartridge.

## M2.6.5 portraits

The requester supplied two 32×32 pixel arrays in this task for
Qilin Remastered. Daedalus starts at sprite 128 and the final red-capped Pilot
at 132. Both occupy the lower graphics bank shared with extended map rows
32–47 (columns 0–31). Keep those bytes reserved. The arrays are separate
from the upstream Qilin graphics and from the reusable dialogue code.
The requester approved including both portraits in this repository and the QArcade web demo. No separate license for standalone reuse was supplied.

## M2 review build

The AI-assisted training.lua adapter and lesson text belong to this example.
The menu adapts the supplied Qilin menu_draw palette, composition and tiles
under the original terms below. Selection and launch use the M2 controls.
The optional framework modules are independent implementations. They include
no Oli414 DTB code. The existing asset terms below still apply.

## Original game and content

The supplied cartridge matches [wslu42/qilin at 7be9388](https://github.com/wslu42/qilin/blob/7be9388af351def7d9b69eab70f1a4facf03c6c6/qilin.p8)
(Git blob `3de311b25f3563345395321f4bb7a7807441d9d2`). The same blob is in
[the QArcade mirror at 87e0659](https://github.com/wslu42/QArcade/blob/87e0659c23b3138fc4cfe72605dd6cd6c32ade54/0UsefulExamples/qilin-game-framework/reference/qilin.p8).
The upstream [MIT license](https://github.com/wslu42/qilin/blob/7be9388af351def7d9b69eab70f1a4facf03c6c6/LICENSE)
is reproduced in [NOTICE](NOTICE). Retain it for copies and substantial
portions of the original work within its grant. It does not supersede
separate component terms.

M1 adapts Survival formations, timing and attack rules. The label, sprite flags, map, sound effects and music sections match the supplied
cartridge after line-ending and final whitespace normalization. The upper
graphics bank retains original art at its original indices. M2.6.5 cleared
35 unused 8×8 cells in the derivative only (14, 18, 25, 27, 29–31, 64–77,
88–93, 104–109, 120, 123). This includes the previous portraits. The
reference cartridge above retains the complete original art. Color
remapping, clipping and animation timing happen at runtime. The historical
[Qilin cartridge](../../5QShooter_wsLu/qilin.p8) was a comparison reference.

## Code and third-party material

- The starting point was the [QArcade 3Qv framework at 9f3eb9c](https://github.com/wslu42/QArcade/blob/9f3eb9cec55fb9562e5ded8e16ecb0f7b34a3b62/0UsefulExamples/qilin-game-framework/framework/qilin_game_framework_3Qv.p8).
  Reusable framework code retains its [framework scope](../../0UsefulExamples/qilin-game-framework/LICENSE_SCOPE.md)
  and [Apache-2.0 terms](../../LICENSE-CODE). M1 changes the controller depth,
  layout, feedback and rendering, and replaces the demo with real-time combat.
  [Photon Runner](https://github.com/wslu42/QArcade/blob/9f3eb9cec55fb9562e5ded8e16ecb0f7b34a3b62/0UsefulExamples/photon_runner/photon_runner.p8)
  informed measurement and reset behavior. Its game and assets are separate.
- MicroQiskit, part of Qiskit, Copyright IBM 2020, retains its
  [upstream Apache-2.0 license](https://github.com/qiskit-community/MicroQiskit/blob/4e5d67708f248c0c4be949ce27ea8d449b07d216/LICENSE).
  M1 preserves the complete simulator prefix from the pinned framework
  (framework blob `614455a0e0e68d28446fdae68ca0b1ab4b21dfc3`), including
  its PICO-8 math shims, lowercase API and notices. No simulator edits
  were made for M1. The [upstream Lua revision](https://github.com/qiskit-community/MicroQiskit/blob/1533c06ad2a7277a26e9d3ec7db13e6e29ec46dc/versions/Lua/MicroQiskit.lua)
  is a comparison point. The exact original import revision of the earlier
  PICO-8 port is undocumented.
- The embedded `as_bits` routine credits [jpjacobs, Stack Overflow answer 9080080](https://stackoverflow.com/a/9080080).
  The source answer is listed under [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/).
  The inherited adaptation produces a fixed-width bit table. Keep this
  attribution and review applicable share-alike obligations before release.

## M1 additions and release review

New game-specific code, visual presentation and documentation remain
reserved under the parent examples policy pending maintainer designation.
No new grant is made for game content, branding or third-party material.
Existing upstream permissions remain in place. The browser export includes the PICO-8 web runtime under its own terms.

OpenAI Codex assisted with implementation, layout iterations, tests and
documentation under maintainer direction. Source and asset comparisons,
native gameplay checks and framework regressions were performed. The maintainer approved the Academy PR and requested this web build.
When packaging a release, include the applicable notices and license texts
with the cartridge and confirm the historical import and content scope.
