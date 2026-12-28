<a name="english"></a>

# Quantum Farmer · Field Academy

[English](#english) · [台灣正體中文](#zh-tw)

[Play online](https://wslu42.github.io/QArcade/play/farmer/) · [Download the cartridge](../../../play/farmer/cart.tic)

Click the player. Keyboard controls start off. Hold Z and X together on the title to enable them. Release both before choosing a stage. Click KB in CIRC to toggle. Choose Guided Tour or Free Play with left/right, a stage with up/down and confirm with Z. Guided Tour starts at any selected stage, shows three illustrated lessons as you play and offers the next stage after the final night. Free Play returns to the title. There is no score gate. Each stage keeps separate local best scores for Guided Tour and Free Play. Older records stay in Guided Tour. Free Play starts at zero. Only a higher score earns NEW BEST.

Both modes rank final Photon totals equally, including early endings. Stage 0 through 4 require 114/133/152, 220/280/340, 210/280/370, 330/420/500 and 650/850/1000 for B/A/S respectively. Lower scores earn C. NEXT shows the next target and the Photon gap. S shows MAX RANK.

| Stage | Days | Daily H / X | Lesson |
| --- | ---: | --- | --- |
| 0 | 4 | 1 / 2 | Eight SPIRA. Each measured shot sends one Power. |
| 1 | 8 | 2 / 1 | Four SPIRA and four Helix. Free replanting and Bell Links. |
| 2 | 12 | 2 / 2 | Spend 8 Roe. Grow Prime to replenish Roe. |
| 3 | 16 | 2 / 2 | Start with 12 Roe. Five storms, five-night forecast and Axon. |
| 4 | 32 | 2 / 2 | Start with 14 Roe. Ten storms and a first-Link bonus. |

Guided Tour pauses before the first three runs of stages 0–3. Stage 4 waits for HELIX to age four nights, then demonstrates resonance when a mature HELIX, two SPIRA and an unused H are available before the first successful Link of the day. Free Play keeps random weather and addresses. Revisit the diagrams in INFO → GUIDE. Right-click to go back one level in PLANT or INFO, then back to CIRC. Outside the composer and pods, right-click in CIRC to return to the previous tab or open the exit confirmation.

The first two stages use 3 qubits and 4 layers, later stages use 4 qubits and 5 layers. Each day has two runs of 16 shots. Glyphs read from high to low bit, tall for 1. Addresses change after each run.

- Click through the title and lessons. In CIRC, pick a gate and click a cell. For CX, click the control then the target on the same row. Right-click cancels a pending placement. With no tool selected, right-click a gate or CX wire to delete the gate. Gold pod glyphs show possible outputs. RUN plays the circuit from bottom to top.
- At dawn from Stage 2, review the five growth stages in PLANT, choose a species and click an empty pod. The preview cycles through full-size sprites every second with their Power thresholds. Mature Power and nights stay visible. In INFO, click a pod to pin its details and click again to release. Open INFO and click GUIDE. If both Power and nights are missing, the pod alternates between them every three seconds.
- Left/right selects a qubit. Release Z for H or X for a bit flip. Hold X, move sideways and release to add CX. Down clears the selected wire. Up launches the circuit.
- From 2, press S at dawn to plant. Pick a pod with arrows, press Z, choose a species and confirm with Z. X returns. Press A to inspect and S from inspection to read the guide. Left/right turns pages. Z returns. X opens the exit prompt.
- Select Farm Report or press Z at Season Result. X or right-click goes back one page. On the report, Z advances, returns to the title or retries an early ending. Shield Saved counts Power protected from storms. Link losses are deducted separately in Photon.
- DAY shows the current day and stage length. If no Roe and no plants remain after night settlement and replanting, the season ends early. Your score counts toward the stage best. Retry or return to the title.
- Fill cyan Power and orange age. SPIRA needs 16 Power and two nights for 19 photons once. Helix needs 19 and four nights for 19 twice. Prime needs 32 and four nights for 4 Roe twice. Axon shields orthogonal neighbors. Inspect an Axon at dawn and confirm removal to reclaim 1 Roe if mature.
- From 1, target exactly two SPIRA addresses differing by two or more bits. Both must receive counts. Each Link pays 6 at night minus exposure at the less protected endpoint. In 4 the first successful Link pays 12 before damage if a Helix is mature at delivery. The second always starts at 6.

Aurora Garden (Tide) is the Farmer theme. Free Play loops all 56 bars in every stage. The title and Guided Tour stages 0–4 loop ten bars starting at bars 9, 1, 5, 19, 31 and 47 respectively. Changing the stage on the title previews its short loop. Lessons, help and day changes keep the music running. Cue changes fade out and in over half a second each.

The Composer V22 B arrangement uses harp and lo-fi nylon at 84 BPM. The four source levels are 4/6/5/4. All cues reference one 60 Hz event list in `score.lua` with two waveforms and two SFX in `audio.hex`. Each two-bar pair lasts 343 frames.

Build from the repository root. Run the test cart in TIC-80 with --skip --cli and look for PASS_FARMER.

~~~sh
python -B ports/tic80/farmer/build.py play/farmer/cart.tic
python -B ports/tic80/farmer/build.py ../farmer-test.tic --smoke
~~~

The QDAV prototype uses original AI-assisted Lua, sprite and sky artwork and the Qilin Composer controls. The web player reuses the existing TIC-80 runtime. See [credits](../../../play/NOTICE.txt).

<a name="zh-tw"></a>

# Quantum Farmer · 農場學院

[English](#english) · [台灣正體中文](#zh-tw)

[線上試玩](https://wslu42.github.io/QArcade/play/farmer/) · [下載卡匣](../../../play/farmer/cart.tic)

第 0～3 關在前三次 RUN 前分頁引導。第 4 關等 HELIX 滿四晚，再於成熟、有兩株 SPIRA 且當日尚有 H、尚未成功連線時示範共振。自由試玩保留隨機天氣與地址。從 INFO → GUIDE 可重看圖解。PLANT 與 INFO 內右鍵逐層返回，頂層回到 CIRC。在 CIRC 的電路與培養槽以外按右鍵回上個分頁，沒有上一頁時先確認是否離開。

鍵盤預設關閉，首頁同時按 Z 和 X 啟用，放開兩鍵後選關。CIRC 的 KB 可切換並維持狀態。點播放器後，左右選循序引導或自由試玩，上下選關，Z 確認。循序引導可從任一關開始，依遊玩進度顯示三頁圖解，最後一晚結算後可前往下一關。自由試玩結束後回首頁。無分數門檻，各關依循序引導與自由試玩分別保存本機最高分。舊紀錄保留在循序引導，自由試玩從零開始。超越原紀錄才顯示 NEW BEST。

兩種模式與提前結局都按最終 Photon 評級。第 0 至 4 關的 B／A／S 最低分依序為 114／133／152、220／280／340、210／280／370、330／420／500、650／850／1000。未達 B 為 C。NEXT 顯示下一級門檻與尚缺分數，S 顯示 MAX RANK。

| 關卡 | 天數 | 每日 H / X | 學習內容 |
| --- | ---: | --- | --- |
| 0 | 4 | 1 / 2 | 預種八株 SPIRA。每次量測結果配送一點 Power。 |
| 1 | 8 | 2 / 1 | SPIRA 和 Helix 各四株。免費原地補種及 Bell Link。 |
| 2 | 12 | 2 / 2 | 開局 8 Roe。培養 Prime 補充 Roe。 |
| 3 | 16 | 2 / 2 | 開局 12 Roe。五晚風暴、五晚預報和 Axon。 |
| 4 | 32 | 2 / 2 | 開局 14 Roe。十晚風暴與首條連線獎勵。 |

前兩關有三個量子位元與四層電路，後三關為四個量子位元與五層電路。每天兩次配送，每次 16 次量測。符文從高位讀到低位，長條為 1。每次配送後地址重排。

- 首頁與引導都可點選。CIRC 先選閘再點格子，CX 依序點同列的控制位與目標位。右鍵取消放置。沒有選取工具時，右鍵點閘或 CX 連線可刪除整個閘。金色地址代表可能的量測結果，按 RUN 由下往上播放電路。
- 第 2 關起，黎明可在 PLANT 查看五個生長階段，選物種後點空槽種植。詳情每秒輪播一階原尺寸圖像與 Power 門檻，並固定顯示成熟所需 Power 和晚數。INFO 點培養槽可固定詳情，再點一次解除。點 INFO 的 GUIDE 查看指南。若同時缺少 Power 和晚數，培養槽會每三秒切換一次剩餘需求。
- 左右選位。放開 Z 放 H，放開 X 翻轉。按住 X 左右移動後放開加入 CX。下清除該線，上鍵執行。
- 第 2 關起黎明按 S 種植。方向鍵選槽，Z 選物種，再按 Z 確認。X 返回。A 檢視，檢視時按 S 開指南。左右翻頁，Z 返回，X 開啟離開確認。
- 結算時點 Farm Report 或按 Z 查看農場報表。X 或右鍵退一頁。報表按 Z 依情況進下一關、回首頁或重試提前結束的關卡。Shield Saved 統計護盾避免的 Power 損失，Link 損失以 Photon 另計。
- DAY 顯示當日與該關總天數。每晚結算及補種後，若 Roe 歸零且全場空槽，當季提前結束。分數照常列入該關最高分紀錄，可重試或回首頁。
- 青色 Power 和橘色年齡都滿即可產出。SPIRA 需 16 點和兩晚，單採 19 光子。Helix 需 19 點和四晚，兩採各 19。Prime 需 32 點和四晚，兩次各產 4 Roe。Axon 保護上下左右。黎明檢視並確認移除成熟 Axon 可回收 1 Roe。
- 第 1 關起，電路只指向兩個位元差至少兩位的 SPIRA 地址，且兩端都收到 Power 即建立連線。夜間每條 6 光子，依防護較弱端扣損。第 4 關每日首條成功連線若配送時已有成熟 Helix，扣損前為 12，第二條仍為 6。

Farmer 主題曲為《Aurora Garden · Tide》。自由遊玩各關皆循環播放完整 56 小節。片頭與引導模式第 0～4 關分別從第 9、1、5、19、31、47 小節開始，各循環 10 小節。在首頁切換關卡即可預聽該關短版。教學、說明與換日不中斷音樂，換曲淡出及淡入各半秒。

採用 Composer V22 B 版的豎琴與 Lo-fi 尼龍弦編曲，速度 84 BPM，四聲道原始音量為 4／6／5／4。各段共用 `score.lua` 的 60 Hz 音符表及 `audio.hex` 的兩組波形與音效，每兩小節為 343 幀。

在儲存庫根目錄建置。用 TIC-80 加上 --skip --cli 執行測試卡匣，確認出現 PASS_FARMER。

~~~sh
python -B ports/tic80/farmer/build.py play/farmer/cart.tic
python -B ports/tic80/farmer/build.py ../farmer-test.tic --smoke
~~~

本 QDAV 原型使用 AI 協作原創 Lua、像素圖與天幕，操作沿用 Qilin Composer 設計。網頁沿用現有 TIC-80 執行環境。見[來源與授權](../../../play/NOTICE.txt)。
