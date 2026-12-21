<a name="english"></a>

# Create your first game · Signal Garden

[English](#english) · [台灣正體中文](#zh-tw)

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

---

<a name="zh-tw"></a>

# 第一款遊戲 Signal Garden

[English](#english) · [台灣正體中文](#zh-tw)

這是一款在本機執行的雙關卡解謎遊戲。先點亮一個位址，再將訊號分到兩個位址。只需改關卡資料，控制器、量測、計分和破關畫面都已備妥。

## 1. 選擇基礎框架

先完成[環境設定](GETTING_STARTED.md#zh-tw)並讀取[框架的 AI 代理指引](../0UsefulExamples/qilin-game-framework/AGENTS.md)。要貢獻作品，請在編輯前議定範圍並[建立分支](GAME_CONTRIBUTION_GUIDE.md#zh-tw)。私人試作留在本機。

| [框架原始檔](../0UsefulExamples/qilin-game-framework/framework/) | 適用情境 |
| --- | --- |
| `qilin_game_framework_3Qv.p8` | 八個位址、縱向五層，本教學採用。 |
| `qilin_game_framework_4Qv.p8` | 十六個位址、縱向五層，框架預設值。 |
| `qilin_game_framework_4Qh.p8` | 四個量子位元、橫向四層，方向操作隨之旋轉。 |
| `qilin_game_framework_3Qv_pvp.p8` | 兩套獨立控制器，各有三個量子位元、三層電路。 |

尾碼表示電路方向，遊戲場地形狀可另外設計。請依循[版面規範](../0UsefulExamples/qilin-game-framework/docs/QILIN_LAYOUT_CONTRACT.md)與[輸入對照表](../0UsefulExamples/qilin-game-framework/docs/QILIN_RESERVED_INPUT_MATRIX.md)，並在[設計簡報](../templates/game/GAME_DESIGN_BRIEF.md#zh-tw)中寫下玩家按下 Run 後應看到的結果。

## 2. 複製一份卡匣

從根目錄執行下方複製指令一次。若目錄已存在，指令會停止。

```sh
python -c "from pathlib import Path; from shutil import copyfile; d=Path('0UsefulExamples/ex_signal_garden_'); d.mkdir(); copyfile(d.parent/'qilin-game-framework/framework/qilin_game_framework_3Qv.p8',d/'ex_signal_garden.p8'); copyfile('templates/game/README.md',d/'README.md')"
```

只編輯新副本，把 `function load_level` 上方的 `levels={...}` 整張表換成下方 Lua 範例，保留模擬器、控制器與素材區段。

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

每關目標合計量測 16 次，位址順序為 q2 q1 q0。第一關要求 16 次全在 001。第二關允許結果在 8 比 8 附近波動，滿分 16 分，達 11 分過關。框架比較完整的量測分布與目標分布來計分。

## 3. 試玩與驗證

從根目錄執行本節第一組指令，加上與入門指南相同的標頭並啟動遊戲。

```sh
python -c "from pathlib import Path; p=Path('0UsefulExamples/ex_signal_garden_/ex_signal_garden.p8'); out=Path('PLAY_signal_garden.p8'); f=out.open('xb'); f.write(b'pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n'+p.read_bytes()); f.close()"
pico8 -run PLAY_signal_garden.p8
```

1. 空電路按上執行，得到 000，第一關 Seed 應失敗。
2. 放開上方向鍵。在最右側量子位元短按並放開 X，再執行一次。001 應出現 16 次。過關後按上進入下一關，再放開。
3. 在 Bloom 關卡最右側短按並放開 O，加入 H 閘後執行。只應出現 000 與 001。若取樣結果未達門檻，請用同一電路重試，別再加一個 H 閘。
4. 過關後按上，確認出現破關畫面。按 O 重玩，並檢查按住確認鍵時不會多加一個閘。

使用入門指南的環境，從根目錄執行第二組指令，進入框架目錄產生靜態預覽。

```sh
cd 0UsefulExamples/qilin-game-framework
python -c "from pathlib import Path; Path('.qilin-cache/garden').mkdir(parents=True,exist_ok=True)"
python tools/render_preview_guided.py ../ex_signal_garden_/ex_signal_garden.p8 -o .qilin-cache/garden/guided.png --native-output .qilin-cache/garden/grid.png --metadata-output .qilin-cache/garden/layout.json --force
cd ../..
```

輸出存入 Git 忽略的本機快取。檢查 PNG 是否裁切內容。預覽工具無法執行任意遊戲邏輯，詳見[預覽流程](../0UsefulExamples/qilin-game-framework/docs/QILIN_AGENT_PREVIEW_WORKFLOW.md)。

## 4. 做出自己的玩法

一次改一條規則。即時遊戲要決定編輯量子閘時世界是否繼續運作、量測路線維持多久，以及沒有結果時如何處理。測試成功和失敗兩種情況，把決定寫進玩家 README。替換示範遊戲迴圈前，先讀[設計者指南](../0UsefulExamples/qilin-game-framework/docs/QILIN_GAME_DESIGNER_GUIDE.md)。

本練習保留示範程式供本機研讀。分享前請替換保留權利的內容或取得許可，並核對[授權指南](GAME_LICENSE_GUIDE.md#zh-tw)。請勿提交未修改的框架副本或仍有待填欄位的檔案。
