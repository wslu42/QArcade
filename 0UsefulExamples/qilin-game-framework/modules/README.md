<a name="english"></a>

# Optional modules · M2.6.5 review

[English](#english) · [台灣正體中文](#zh-tw)

Qilin Remastered ships with Lite. Use --profile full to reproduce the original engine. See [Full and Lite](../docs/MICROQISKIT_PROFILES.md#english) to compare profiles.

Build a local Qilin cartridge from the framework directory.
Use an unused output path. The assembler refuses overwrites.

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/PLAY_M265.p8 --dialogue --tutorial --profile lite --adapter ../ex_qilin_remastered_/training.lua --native
pico8 -run .qilin-cache/PLAY_M265.p8
```

Use Up/Down and press O (keyboard Z) once to select. Pause → Main Menu
returns to the title. The base cart still starts directly in Survival.

- Training contains Academy 00–15. O reveals or advances text. Release before editing. Run with Up. Clear the preset X in 04. Observe Counts in 05–07. Build GHZ in 11. Cause PARTIAL and WEAK in 12–13. Solve three trials in 14. Confirm in 15 to start Survival. Pause to retry or exit.
- Practice keeps one stationary target until a hit. Pause → New Target skips it.
- Survival alone advances enemies, counts escapes and saves BEST.

## Assembly and ownership

Use the same command with a headerless source and a new destination.
Omit the adapter to link only the requested APIs. No flags gives an exact
copy. Choose either module or both. The optional Lua adapter runs after
module definitions, before asset sections. It supplies all game behavior.
Omit `--native` to retain headerless output. Keep generated copies local.
See [scope](../LICENSE_SCOPE.md), [Qilin provenance](../../ex_qilin_remastered_/LICENSE_SCOPE.md)
and the [training plan](../../ex_qilin_remastered_/PLAN.md#english).
The original DTB code is excluded.

## Dialogue API

For optional paired portraits, omit size and face. Set these style fields
on a full-width box with 36 pixels free above it. Each ID is the top-left
sprite of a contiguous 4×4 tile block. Qilin reserves sheet 2 for this pair.

```lua
faces={128,132},offset=44,speaker=1,lit=15,dim=5,
shade="1,2,5,2,5,1,5,2,5,10,5,12,5,5,13"
```

Set speaker to 1 (default) or 2 before drawing. offset is measured from
the left portrait in pixels. shade maps indices 1–15 for the listener
using pal(split(...)). Draw with the default palette. The renderer resets
it with pal() and omits portraits for passive prompts.

Optional style.icon(index,x,y) draws a game-owned 8×8 inline icon. Use @0
through @9 in plain P8SCII dialogue. Each occupies eight pixels and one
reveal step. Slots 16–25 are reserved internally in icon mode. Without
this callback @digits stay literal. Restore any changed palette in the callback.
Qilin uses @0–@7. The framework imposes no lane or sprite order.

- `qa_say(style,text,passive)` queues wrapped pages. Supply nonempty,
  single-paragraph P8SCII text and x, y, w, h, bg, edge, ink. Use the default
  4/8 pixel font, height 8 × rows + 4 and at least 16 text pixels after
  padding. Optional face and size (8, 16 or 24) place a portrait on the
  left. Set right=true to mirror placement. Allow size + 4 extra pixels
  horizontally and a height of at least size + 4. voice and nextfx are optional SFX.
- `qa_read(box,confirm)` takes a fresh edge from the modal owner each frame.
  True on return signals final completion once. `qa_box(box)` only draws.
  A passive instruction must fit one page. It never consumes input.
- The [input matrix](../docs/QILIN_RESERVED_INPUT_MATRIX.md) still applies.
  On modal exit wait for all players to release every button. Keep O+X
  reserved. Do not interrupt an active CNOT gesture with a new modal.

## Director API

Create `t=qa_begin(steps)` with a nonempty array. Each step supplies
`check(saved,measurement)` returning pass, fail or sample and optionally
`observe(t,event,value)`. The host sends `qa_event(t,event,value)`.

| State | Event and data | Next |
| --- | --- | --- |
| intro | dialogue_complete, or synthetic completion without text | focus |
| focus / retry | ready after host setup | practice |
| practice | cursor_changed, gate_added, gate_rejected, qubit_cleared | observe in place |
| practice | circuit_run with the pre-run grid, kept by reference | resolve |
| resolve | measurement_ready with counts and outcome | validate once |
| resolve | effect_complete after the last animation | feedback, emit objective_complete, objective_failed or sample_retry |
| feedback | dialogue_complete | next intro, retry or complete |

Keep the saved grid intact by replacing the active grid on Run. Only fail
increments tries. Restart the same step with restart or stop with exit.
The host owns timing, input gates, score isolation and hints. Use
`qa_focus(x,y,w,h,phase,color)` for a pulsing outline and arrow. Pass
actual layout coordinates for the selected player and orientation.

## Verification

Run the framework suite and play all three modes in native PICO-8. Replace /path/to/pico8 below. The budget tool
reads the native INFO screen in an isolated directory and subtracts an empty
probe. It assumes the standard INFO layout. Use trusted local inputs only.

```sh
python -m unittest discover -s tests -v
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --profile lite --adapter ../ex_qilin_remastered_/training.lua --limit 8192
```

Lite core 4,993 tokens, Dialogue +781, Director +314, adapter +1,624.
Total 7,712 of 8,192. Native PNG code 42,508 bytes, compressed 14,594.
Full uses 8,124 tokens (68 free). Recheck after edits.

<a name="zh-tw"></a>

# 選配模組 · M2.6.5 驗收

[English](#english) · [台灣正體中文](#zh-tw)

Qilin Remastered 發行版使用 Lite。若要還原完整引擎，請改用 --profile full。版本比較請見 [Full 與 Lite](../docs/MICROQISKIT_PROFILES.md#zh-tw)。

在框架目錄執行以下指令，產生含三種模式的本機 Qilin 卡匣。請使用新檔名，組裝工具拒絕覆寫。

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/PLAY_M265.p8 --dialogue --tutorial --profile lite --adapter ../ex_qilin_remastered_/training.lua --native
pico8 -run .qilin-cache/PLAY_M265.p8
```

上下選擇，短按 O（鍵盤 Z）進入。暫停選單的 Main Menu 可回到標題。原卡匣仍直接進入 Survival。

- Training 收錄 00–15 課。按 O 顯示整頁或前進，放開後編輯，按上執行。04 清掉預放的 X，05–07 觀察次數，11 建立 GHZ，12–13 觸發 PARTIAL 與 WEAK，14 完成三組測驗，15 確認進入 Survival。暫停可重試或離開。
- Practice 每次出現一組靜止目標，擊破後更換。暫停選單的 New Target 可跳過目標。
- 只有 Survival 的敵人會下落，並計算漏接和儲存 BEST。

## 組裝與權責

將來源換成其他無標頭卡匣，指定新目的地即可。省略轉接程式時只加入所選 API。
無選項會逐位元組複製原檔，可單選或同時選用兩個模組。遊戲專屬的 Lua 轉接程式
接在模組定義之後、素材之前。省略 `--native` 可保留無標頭格式。匯出檔留在本機。
請見[框架授權範圍](../LICENSE_SCOPE.md)、[遊戲來源](../../ex_qilin_remastered_/LICENSE_SCOPE.md)
與[教學計畫](../../ex_qilin_remastered_/PLAN.md#zh-tw)。未移植原版 DTB。

## 對話 API

雙頭像選配模式省略 size、face，對話框上方留 36 像素。每張頭像取 4×4 格的左上角編號。
Qilin 使用第 2 頁，設定 faces={128,132}、offset=44、lit=15、dim=5，
shade="1,2,5,2,5,1,5,2,5,10,5,12,5,5,13"。
繪製前將 speaker 設為 1（預設）或 2。offset 為兩頭像左緣的像素間距。
聆聽者以 pal(split(...)) 對應色號 1–15。請從預設色盤繪製，完成後會呼叫 pal()。
操作提示不顯示頭像。

選用 style.icon(index,x,y) 可由遊戲繪製 8×8 行內圖示。純文字中以 @0 至 @9 表示，
每個圖示寬八像素，逐字顯示時占一步。啟用時內部保留字碼 16–25，未啟用時 @ 與數字照常呈現。
回呼若修改色盤須自行還原。Qilin 使用 @0 至 @7，框架不指定航道或素材順序。

- `qa_say(style,text,passive)` 將文字換行並排入頁面佇列。傳入非空的單段 P8SCII 文字與
  x、y、w、h、bg、edge、ink。採標準 4／8 px 字型，高度為行數乘 8 加 4，
  扣掉留白後至少保留 16 px 文字寬度。選填 face 和 size（8、16 或 24）顯示左側頭像，
  right=true 可放到右側。額外預留 size + 4 的寬度，總高度至少 size + 4。
  voice 和 nextfx 可指定逐字與翻頁音效。
- `qa_read(box,confirm)` 每幀接收對話狀態傳入的新按鍵事件，整個佇列結束時只回傳一次真值。
  `qa_box(box)` 僅負責顯示。常駐指令須在一頁內放完，不接管輸入。
- 依循[輸入規範](../docs/QILIN_RESERVED_INPUT_MATRIX.md)。對話結束等待所有玩家放開按鍵。
  保留 O+X，選取 CNOT 目標期間不插入新對話。

## 教學控制器 API

以非空步驟陣列建立 `t=qa_begin(steps)`。每步提供 `check(saved,measurement)`，
回傳 pass、fail 或 sample，可另提供 `observe(t,event,value)`。
遊戲呼叫 `qa_event(t,event,value)` 傳送事件。

| 狀態 | 事件與資料 | 下一步 |
| --- | --- | --- |
| intro | dialogue_complete，無文字時由遊戲直接送出 | focus |
| focus / retry | 場景備妥後送 ready | practice |
| practice | cursor_changed、gate_added、gate_rejected、qubit_cleared | 原地觀察 |
| practice | circuit_run 傳入執行前的電路，保留參照 | resolve |
| resolve | measurement_ready 帶入次數與結果 | 驗證一次 |
| resolve | 最後一個特效結束後送 effect_complete | feedback，回傳 objective_complete、objective_failed 或 sample_retry |
| feedback | dialogue_complete | 下一個 intro、retry 或 complete |

執行時以新電路取代目前電路，避免改到保留的參照。只有 fail 會累計失敗次數。
restart 重試當前步驟，exit 離開。遊戲管理時間、操作權、計分隔離與提示。
`qa_focus(x,y,w,h,phase,color)` 可繪製閃爍框與箭頭，請依玩家及版型傳入實際座標。

## 驗證

執行框架測試，並在原生 PICO-8 試玩三種模式。請替換下方 /path/to/pico8。
容量工具在隔離目錄讀取標準 INFO 畫面，扣除空白量測程序的成本。僅使用可信的本機輸入。

```sh
python -m unittest discover -s tests -v
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --profile lite --adapter ../ex_qilin_remastered_/training.lua --limit 8192
```

Lite 核心 4,993 tokens、對話 +781、教學控制器 +314、轉接程式 +1,624，共 7,712／8,192。原生 PNG 卡匣程式碼 42,508 位元組，壓縮後 14,594 位元組。Full 使用 8,124 tokens，剩餘 68。修改後請重測。
