<a name="english"></a>

# Qilin Remastered M2 plan · QDaV operator training

[English](#english) · [台灣正體中文](#zh-tw)

**Shipped first** — [Survival](README.md) uses the shared screen geometry below.
**M2.0–M2.5** [Play the full course and three modes](../qilin-game-framework/modules/README.md#english).
The base cart still opens Survival.

## M2.6 migration

- .0–1 · Use the [standard](../../docs/terminology/README.md#english) and [series register](README.md#english). Audit player text separately from code identifiers.
- .2 · Superseded in the M2.6.5 review. Use Fireline boxes with one pixel of padding around the five-by-four bars. Training shares the 60-frame phase clock across all boxes, cycling yellow, gray, white and gray every 15 frames. Dialogue uses plain text. Introduce binary strings after explaining the Computational Basis in lesson 08.
- .3 · ex_qilin_remastered.p8 and training.lua translate extra and no beam to WEAK and NO LASER. Keep event keys, family names, matching priority, input, scoring and layout.mission stable.
- .4 · [Academy 00–15](ACADEMY.md#english) is a design checkpoint. Previewed Counts for 45 frames in Training lesson 04 only, using the existing H exercise. Lite uses 7,366 of 8,192 tokens (+275 including 69 for Counts), Full 7,778. Recheck both after adding lessons.
- .5 · Implemented 00–15 in Training with paired portraits and temporary Counts. See [review instructions](ACADEMY.md#english). .6 · Migrate Training / Practice / Survival to Academy / Simulator / Mission in the menu, HUD and story. .7 · Verify portability and both profiles. .8 · Update index.html, site/app.js, controls, exports and Pages together after acceptance. Public copy follows the published cart until then.

The following M2.0–5 plan is historical. Earlier scripts and labels describe that release.

## Screen contract

Keep the same 128×128 screen in both modes. All coordinates are pixels from
the top left. The sidebar stays fixed while a player learns the controls.

| Region | Geometry | Survival | Training |
| --- | --- | --- | --- |
| Field | x 0–79, y 0–127 | Moving formations | Stationary formations, even in the final test |
| Logo and status | x 84–127, y 0–39 | QILIN, KILL, MISS, BEST | QILIN, lesson, name, step |
| Feedback | x 84, y 42, 44×6 | Brief action or shot result | Same, blank when idle |
| Composer | x 91, y 49, 37×40 | Three depths and sprite 6 | Identical |
| Key map | x 84, y 90, 44×29 | Visible | Hide the whole map while dialogue is visible |
| B2 overlay | x 0–127, y 90–117 | Off | Draw last, without moving the y=120 baseline |

BEST starts at y=31. Feedback starts two pixels lower than the approved
y=40 mockup, leaving six clear rows after the five-pixel text.
Keep the original lane pitch, shot origin, collision coordinates and effects.
Render B2 with a black fill, light grey border, white text at x=30 and
y=93/101/109, and Daedalus (sprite 75, 24×24) at (2,92). Wrap by pixel width.
Allow 96 pixels per row, reserving eight on the last row for a modal O prompt.
Show no prompt during practice. Hide B2 for independent challenges.

## Optional modules and ownership

- **Dialogue Engine** owns playback, wrapping, page completion and drawing.
  A game supplies speaker, portrait, colors, sound and text. Reveal one
  character per frame with a six-frame pause at periods. Use SFX 11 for
  non-space characters and 12 for advancing in Qilin. O finishes typing,
  then advances on a fresh press. Report page completion once. Allow a
  persistent instruction with no input handling.
- **Tutorial Director** owns step, target, allowed actions, hints, retry and
  exit. It can run without text. Observe cursor changes, gate commits or
  rejection, clear, pre-run grid, counts, result and effect completion.
  Validate the grid before Run clears it. Use the game's actual simulation
  and collision results. Keep the five shot outcomes in Qilin.
- **Game** owns Daedalus, dialogue, lesson data, aiming rules, art and SFX.
  Assemble either module, both or neither before export. Aim for zero
  additional tokens when omitted. Keep the four base cartridges independent.
  Review any new framework license scope separately.
- [Oli414's DTB](https://www.lexaloffle.com/bbs/?pid=35126) is historical
  reference. Its cart lists [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).
  Design new code independently. Do not transplant DTB or assume Apache
  permission. Obtain separate clearance before any reuse outside those terms.

## Interaction and recovery

Follow the [input matrix](../qilin-game-framework/docs/QILIN_RESERVED_INPUT_MATRIX.md).
Completion takes priority over modal, release handoff, mode chord and controller.
One owner reads input per frame. On modal exit wait for every button to be up.
Practice keeps O as H. During a held CNOT gesture update passive hints only.

Explain → focus → practice → resolve → feedback → retry or advance.
Disable descent, automatic spawns, deadlines and all score or best writes
throughout training. Keep stars, arm motion, beams, flash, return pulse and
bursts running. Let effects finish before resetting. On error show a concept,
then highlight the qubit, then give exact inputs. Retry the current step.
With a correct circuit but unlucky sampling, restore the pre-run grid and
offer another Run. Never claim an effect that did not occur. Pause offers
exit to Survival. Reset the grid, enemies, transient effects, KILL and MISS,
retain BEST and return at normal speed after release.

## Lesson script and acceptance

Target 3–5 minutes at the player's pace. English lines are draft cartridge
copy. Start guided exercises at q0 unless specified. O maps to Z on the web.

| ID | Daedalus | Player action and pass condition |
| --- | --- | --- |
| 00 | Welcome to QDaV. I'm Daedalus. Let's calibrate Qilin. | O advances. Holding it must leave the grid empty. |
| 01 | Empty grid. Fire at 000. | Up. All 16 shots at 000, flash and burst. |
| 02 | Flip the last bit. | Tap X on q0, Up. Hit 001. |
| 03 | Find q2 on the left. | Clear a mistaken gate with Down. Move left twice, X, Up. Hit 100. |
| 04 | Tap O for H. Try two lanes. | H on q0, Up. Expect 000 and 001. Retry sampling if needed. |
| 05 | Hold X. Tap Left. Release X. | After H on q0, commit CNOT q0→q1, then Up. Validate order and the 000/011 pair. |
| 06 | Hit just one end. Watch the link. | Empty Run against 000/011. Wait for PARTIAL and a round trip. Then destroy both together. |
| 07 | Try H against a single 000. | H on q0 then Run. Observe EXTRA with short dim beams blinking together. Retry the demonstration if sampled differently. Clear and fire at 000. |
| 08 | Three formations. Take your time. | One stationary target at a time. Hit 010, then 000/100, then 000/110. No dialogue unless help is needed. |
| 09 | Four of sixteen lights a lane. Happy shooting! | O exits through handoff to a clean Survival run. |

Example recovery lines include “Check the last bit”, “Match both ends” and
“Correct circuit. Sample again.” Explain MISS as no overlap and NO BEAM
as no lane reaching four samples. Count escaped enemies only in Survival.

## Delivery gates

1. Specify module interfaces and test all four selection combinations.
2. Test page fit, held inputs, release, CNOT, retry, exit and score isolation.
3. Integrate lessons and a Training / Survival / Practice menu. Inspect all
   128×128 states including the longest text, prompt and result strings.
4. Test framework compatibility on 3Qv, 4Qv, 4Qh and 3Qv PVP, including
   rotated controls and player isolation. Run native and browser checks.

Planning baseline from native INFO measurements before the layout update
was 5,367 of 8,192 tokens for M1. Allow about 900–1,570 for training and
about 300 for menus. Target about 7,200 total. Measure tokens, characters,
compressed size and runtime performance before release. Estimates are
planning targets. Measured tokens are 531 for dialogue, 314 for the director
and 1,291 for the campaign, menu and integration (7,503 with Full or 7,091 with Lite, including Survival).

---

<a name="zh-tw"></a>

# Qilin Remastered M2 規劃 · QDaV 操作員訓練

[English](#english) · [台灣正體中文](#zh-tw)

**本次先交付** [生存模式](README.md#zh-tw)的統一版面。
**M2.0–M2.5** [試玩完整教學與三種模式](../qilin-game-framework/modules/README.md#zh-tw)。原卡匣仍直接進入 Survival。

## M2.6 遷移

- .0–1　依[共用標準](../../docs/terminology/README.md#zh-tw)與[系列決策](README.md#zh-tw)分開盤點玩家文字與程式名稱。
- .2　M2.6.5 驗收時調整為發射線框選。五乘四像素的柱形四邊各留一像素。共用 60 幀動畫時鐘，每 15 幀依序切換黃、灰、白、灰。對話使用純文字，第 08 課說明計算基底後才使用二進位字串。
- .3　ex_qilin_remastered.p8 與 training.lua 將 extra、no beam 顯示為 WEAK、NO LASER。保留事件名稱、敵人類別、判定順序、操作、計分與 layout.mission。
- .4　[學院 00–15](ACADEMY.md#zh-tw)為課程設計。當時 12 步只在 Training 第 04 課 H 練習試顯次數 45 幀。Lite 使用 7,366／8,192 tokens（增加 275，含次數顯示 69），Full 使用 7,778。加課後重測。
- .5　Training 已整合 00–15 課、雙頭像與暫時次數顯示。參閱[驗收說明](ACADEMY.md#zh-tw)。.6　選單、資訊欄和世界觀將 Training、Practice、Survival 依序改為 Academy、Simulator、Mission。.7　驗證可攜性與兩種版本。.8　驗收後同步更新 index.html、site/app.js、按鍵、匯出檔與 Pages。此前公開文案維持發行版內容。

以下保留 M2.0–5 歷史規劃與當時台詞。

## 畫面規格

兩種模式共用 128×128 畫面，以下座標以左上角為原點。練習與實戰的操作區固定在同一位置。

| 區域 | 座標與尺寸 | 生存模式 | 訓練模式 |
| --- | --- | --- | --- |
| 戰場 | x 0–79，y 0–127 | 編隊下落 | 包含最終驗收，敵人全程靜止 |
| 標誌與資訊 | x 84–127，y 0–39 | QILIN、KILL、MISS、BEST | QILIN、課次、名稱、步驟 |
| 操作回饋 | x 84，y 42，44×6 | 短暫顯示操作或射擊結果 | 相同，平時留白 |
| 電路編輯器 | x 91，y 49，37×40 | 三層電路與角色圖塊 6 | 相同 |
| 操作對照表 | x 84，y 90，44×29 | 顯示 | 對話開啟時整區隱藏 |
| B2 對話層 | x 0–127，y 90–117 | 關閉 | 最後疊上，保留 y=120 發射基準線 |

BEST 從 y=31 開始。回饋文字由預覽的 y=40 下移兩格，與五像素高的計分文字之間留六列空白。
保留航道間距、雷射起點、碰撞座標與特效。B2 用黑底、淺灰框、白字，文字從 x=30、
y=93／101／109 開始，左側 (2,92) 顯示 Daedalus 頭像（圖塊 75，24×24）。
依實際像素換行，每行可用 96 px。需要確認時末行保留 8 px 給 O 提示。
練習中不顯示確認符號，自主驗收收起對話框。

## 選配模組與權責

- **Dialogue Engine 對話引擎**負責播放、換行、翻頁與繪製。遊戲提供角色、頭像、配色、音效與台詞。
  每幀一字，句號停六幀。Qilin 非空白字元使用音效 11，翻頁使用 12。按 O 立即完成文字，
  再按一次前進。每頁只回報一次完成事件。常駐指令可只顯示、不接管輸入。
- **Tutorial Director 教學控制器**負責步驟、目標、允許操作、提示、重試與離開，也可搭配純視覺教學。
  觀察游標、閘加入或拒絕、清除、執行前電路、量測次數、結果與特效結束。Run 清空電路前先驗證。
  沿用遊戲實際模擬與碰撞結果，五種射擊判定由 Qilin 負責。
- **遊戲層**保留角色、台詞、關卡、瞄準規則、美術及音效。匯出前可單選、全選或全不選。
  未選用時以零額外 token 為目標，維持四份基礎卡匣獨立。新增框架程式須另審授權範圍。
- [Oli414 的 DTB](https://www.lexaloffle.com/bbs/?pid=35126) 只供歷史追溯。
  卡匣標示 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/)。
  對話引擎獨立設計，不移植 DTB，也不推定適用 Apache。超出既有條款的重用須另取得許可。

## 操作與重試

遵守[輸入規範](../qilin-game-framework/docs/QILIN_RESERVED_INPUT_MATRIX.md)。
依序由完成畫面、對話、放鍵交接、模式組合鍵、控制器取得輸入權，每幀只有一方讀取。
結束對話時等待所有按鍵放開。練習時 O 仍加入 H 閘。按住 X 選 CNOT 目標期間只更新提示，不搶走操作權。

流程為解說、聚焦、練習、判定、回饋、重試或前進。訓練全程停用下落、自動生怪、限時及所有計分與最佳紀錄寫入。
星空、連線動畫、雷射、閃白、往返脈衝與爆破繼續播放。等特效結束再重設。
失敗時依序給概念提示、高亮量子位元、提供按鍵順序，只重試當前步驟。
若電路正確但取樣未達標，還原執行前的電路並邀請再次量測，台詞必須符合實際畫面。
可由暫停選單離開訓練。清空電路、敵人、暫時特效、KILL 與 MISS，保留 BEST，放鍵後以正常速度開始生存模式。

## 課程台詞與驗收

預估 3–5 分鐘，玩家自行掌握速度。英文段落為卡匣台詞草案，下表為中文對照。
除另有指定外，引導練習從 q0 開始。網頁版 O 鍵預設對應鍵盤 Z。

| 課次 | Daedalus 台詞 | 操作與通過條件 |
| --- | --- | --- |
| 00 | 歡迎加入 QDaV。我是 Daedalus，先來校準 Qilin。 | O 前進，持續按住也不能誤加閘。 |
| 01 | 空電路，瞄準 000。 | 按上，16 次皆為 000，閃白後爆破。 |
| 02 | 翻轉最後一位。 | 在 q0 短按 X 再按上，擊中 001。 |
| 03 | 找到左邊的 q2。 | 按下清除誤放的閘。左移兩次，按 X 再按上，擊中 100。 |
| 04 | 按 O 加入 H。試試兩條航道。 | q0 加 H 再按上，目標 000 與 001。必要時重新取樣。 |
| 05 | 按住 X，短按左，再放開 X。 | 先在 q0 加 H，接著建立 q0→q1 的 CNOT 並按上。驗證順序與 000／011 雙體。 |
| 06 | 只打一端，觀察連線。 | 空電路射擊 000／011，觀察 PARTIAL 與脈衝往返，再同時擊破兩端。 |
| 07 | 用 H 射擊單體 000。 | q0 加 H 後執行，觀察 EXTRA 的短程暗光同步閃爍。取樣不同可重試示範。清空後射擊 000。 |
| 08 | 三組編隊，慢慢來。 | 一次一組靜止敵人。依序擊中 010、000／100、000／110。需要提示時才顯示對話。 |
| 09 | 16 次中至少 4 次就能發射。祝你射擊愉快！ | O 確認，放鍵後開始乾淨的新局。 |

提示例句包含「檢查最後一位」、「同時擊中兩端」、「電路正確，再量測一次」。
MISS 表示未命中任何目標，NO BEAM 表示沒有航道達到四次。僅在生存模式計算逃脫編隊。

## 交付與驗證

1. 定義模組介面，測試兩個選配模組的四種組合。
2. 測試文字邊界、長按、放鍵、CNOT、重試、退出與計分隔離。
3. 整合課程與訓練、生存、練習選單。在 128×128 檢查最長文字、提示與射擊結果。
4. 驗證 3Qv、4Qv、4Qh、3Qv PVP 的相容性，包含旋轉方向與雙人輸入隔離。執行原生與瀏覽器測試。

版面變更前，M1 的原生 INFO 量測基準為 5,367／8,192 tokens。訓練預估增加 900–1,570，
選單約 300，總量目標約 7,200。發行前須重新量測 token、字元數、壓縮容量與執行效能。
上述為規劃預算。對話實測 531 tokens、教學導演 314、課程、選單與遊戲整合 1,291，含 Survival 的 Full 版共 7,503，Lite 發行版共 7,091。
