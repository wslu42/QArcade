<a name="english"></a>

# Getting started with QArcade

[English](#english) · [台灣正體中文](#zh-tw)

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

---

<a name="zh-tw"></a>

# QArcade 入門

[English](#english) · [台灣正體中文](#zh-tw)

可以直接在本機研究或試玩，無須公開分支。重用或分享前請先讀[授權範圍總覽](../LICENSE)和[遊戲授權指南](GAME_LICENSE_GUIDE.md#zh-tw)。

## 取得儲存庫副本

只想試玩，可以下載原始碼，或在已安裝 Git 的終端機執行下方指令，從官方儲存庫複製到空目錄。

```sh
git clone https://github.com/wslu42/QArcade.git
cd QArcade
git remote -v
git status -sb
```

打算從個人分支儲存庫（fork）貢獻，請改走[貢獻指南](GAME_CONTRIBUTION_GUIDE.md#zh-tw)的 fork 流程。未獲公開許可的個人素材請勿放進公開的 fork。

## 試玩 [Photon Runner](../0UsefulExamples/photon_runner/photon_runner.p8)

請先[安裝 PICO-8](https://www.lexaloffle.com/pico-8.php)。遊戲執行時不需 Python 或量子雲端帳號。下方指令用 Python 3.11 組裝本機卡匣，請從儲存庫根目錄執行。Windows 必要時可把 `python` 換成 `py -3.11`。

```sh
python -c "from pathlib import Path; p=Path('0UsefulExamples/photon_runner/photon_runner.p8'); out=Path('PLAY_photon_runner.p8'); f=out.open('xb'); f.write(b'pico-8 cartridge // http://www.pico-8.com\nversion 32\n__lua__\n'+p.read_bytes()); f.close()"
pico8 -run PLAY_photon_runner.p8
```

維護中的遊戲原始檔省略了原生卡匣標頭。請在 PICO-8 開啟匯出的 `PLAY_` 副本。把含圖像資料的整份檔案貼到 Lua 編輯器，可能在 `__gfx__` 出現語法錯誤。

若 PATH 找不到 PICO-8，請用安裝好的執行檔開啟副本。範例加上版本 32 的標頭，不會覆寫既有檔案。修改原始檔後，請換個以 `PLAY_` 開頭的檔名重新匯出，僅留在本機。已有標頭的卡匣請勿重複加上標頭。

先用空電路按上方向鍵，再於最右側量子位元短按並放開 X，重新按上。觀察生效路線從 000 變為 001。清空後改用 O，多跑幾次比較量測次數的變化。阻擋物、護盾與 CNOT 選取方式請見[操作說明](../0UsefulExamples/photon_runner/README.md)。

## 選擇學習範例

| 問題 | 範例 | 觀察重點 |
| --- | --- | --- |
| 哪些狀態會保留？ | Photon Runner | `project_circuit` 遇到穩定投影會換路線，不穩定時保留原路線。 |
| 哪些效果只發生一次？ | [Qilin Remastered](../0UsefulExamples/ex_qilin_remastered_/README.md#zh-tw) | 完全符合時記分一次，射擊不穩定時不發出光束。 |
| 如何排下十六種狀態？ | [Quantum Orchard](../0UsefulExamples/ex_quantum_orchard_/README.md) | 四量子位元的版面與回饋。 |
| 雙人如何共用畫面？ | [Quantum Pong](../0UsefulExamples/ex_qpong_pvp_/README.md) | 各自的輸入與控制區域。 |

## 準備創作

使用 Python 3.11，在根目錄執行 `python -m venv .venv`。Bash 用 `source .venv/bin/activate`，PowerShell 用 `.\.venv\Scripts\Activate.ps1` 啟用環境。依[框架安裝說明](../0UsefulExamples/qilin-game-framework/README.md)，在啟用後的環境執行下方指令。

```sh
cd 0UsefulExamples/qilin-game-framework
python -m pip install -r requirements.txt
python -m unittest discover -s tests -v
cd ../..
```

測試通過代表共用框架通過檢查。遊戲是否有趣、原生卡匣能否載入，仍需實測。沒有 PICO-8 時請先走預覽流程，並註明尚未原生驗證。接著可選擇[第一款遊戲教學](CREATE_YOUR_FIRST_GAME.md#zh-tw)或 [AI 協作指南](AI_COLLABORATION_GUIDE.md#zh-tw)。
