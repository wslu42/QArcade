<a name="english"></a>

# Optional modules · M2.0–M2.2 review

[English](#english) · [台灣正體中文](#zh-tw)

Build a local two-exercise Qilin cartridge from the framework directory.
Use an unused output path. The assembler refuses overwrites.

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/PLAY_M22.p8 --dialogue --tutorial --adapter ../ex_qilin_remastered_/training.lua --native
pico8 -run .qilin-cache/PLAY_M22.p8
```

Use PICO-8 O (keyboard Z) to reveal a page, then press again to advance.
Release all buttons before practice. The bottom panel now shows instructions.
Tap X, then Up to hit 001. In the second exercise try Up alone to see PARTIAL.
After retry, tap O on q0, hold X, tap Left, release X and press Up. If the
correct circuit samples poorly, confirm and fire the restored grid again.
Use Pause to retry the step or exit. Finishing returns to Survival.
The menu there offers training again. No training score or BEST writes.

## Assembly and ownership

Use the same command with a headerless source and a new destination.
Omit the adapter to link only the requested APIs. No flags gives an exact
copy. Choose either module or both. The optional Lua adapter runs after
module definitions, before asset sections. It supplies all game behavior.
Omit `--native` to retain headerless output. Keep generated copies local.
See [scope](../LICENSE_SCOPE.md), [Qilin provenance](../../ex_qilin_remastered_/LICENSE_SCOPE.md)
and the [training plan](../../ex_qilin_remastered_/PLAN.md#english).
The original DTB code is excluded. The two exercises are integration checks.
The ten-lesson campaign and main menu remain future work.

## Dialogue API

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

Set PICO8_EXE to the absolute executable path for native tests. Without it
the two native tests skip. Replace /path/to/pico8 below. The budget tool
reads the native INFO screen in an isolated directory and subtracts an empty
probe. It assumes the standard INFO layout. Use trusted local inputs only.

```sh
python -m unittest discover -s tests -v
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --adapter ../ex_qilin_remastered_/training.lua --limit 7200
```

Measured on this branch against Qilin Survival. Core 5,367 tokens,
Dialogue +531, Director +314, both 6,212, acceptance build 7,001 of 8,192.
The demo adapter accounts for 789 and will need consolidation before the
full campaign. Recheck all limits on the final cart.

---

<a name="zh-tw"></a>

# 選配模組 · M2.0–M2.2 驗收

[English](#english) · [台灣正體中文](#zh-tw)

在框架目錄執行以下指令，產生含兩個練習的本機 Qilin 卡匣。請使用新檔名，組裝工具拒絕覆寫。

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/PLAY_M22.p8 --dialogue --tutorial --adapter ../ex_qilin_remastered_/training.lua --native
pico8 -run .qilin-cache/PLAY_M22.p8
```

按 PICO-8 的 O（鍵盤 Z）顯示整頁，再按一次前進。放開所有按鍵後開始練習。
底部對話框會改成常駐指令。先短按 X，再按上擊中 001。第二題可先空電路按上觀察 PARTIAL。
重試時在 q0 短按 O，按住 X、短按左、放開 X，再按上。若正確電路取樣未達標，
確認後會還原電路，可再次按上。暫停選單可重試當前步驟或離開。完成後回到 Survival，
可從暫停選單重新進入訓練。練習期間不計分、不寫入 BEST。

## 組裝與權責

將來源換成其他無標頭卡匣，指定新目的地即可。省略轉接程式時只加入所選 API。
無選項會逐位元組複製原檔，可單選或同時選用兩個模組。遊戲專屬的 Lua 轉接程式
接在模組定義之後、素材之前。省略 `--native` 可保留無標頭格式。匯出檔留在本機。
請見[框架授權範圍](../LICENSE_SCOPE.md)、[遊戲來源](../../ex_qilin_remastered_/LICENSE_SCOPE.md)
與[教學計畫](../../ex_qilin_remastered_/PLAN.md#zh-tw)。未移植原版 DTB。
兩道練習供整合驗收，完整十課及主選單留待後續版本。

## 對話 API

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

將 PICO8_EXE 設為執行檔絕對路徑，否則會略過兩項原生測試。請替換下方 /path/to/pico8。
容量工具在隔離目錄讀取標準 INFO 畫面，扣除空白量測程序的成本。僅使用可信的本機輸入。

```sh
python -m unittest discover -s tests -v
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --adapter ../ex_qilin_remastered_/training.lua --limit 7200
```

本分支實測 Survival 核心 5,367 tokens、對話 +531、教學控制器 +314、兩者合計 6,212，
加上驗收轉接程式後為 7,001／8,192。驗收轉接程式占 789 tokens，實作完整課程前須整併。
正式卡匣發行前重新檢查各項容量。
