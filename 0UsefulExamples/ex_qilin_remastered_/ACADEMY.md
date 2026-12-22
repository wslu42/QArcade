<a name="english"></a>

# Qilin Academy · Basic

[English](#english) · [台灣正體中文](#zh-tw)

M2.6.5 review build. Choose Training. The 16 lessons contain 18 interactive steps. The script below gives teaching intent. [training.lua](training.lua) contains the compact English dialogue. Daedalus alone speaks. The two portraits appear only for modal dialogue. In lesson 11 the restored Bell circuit reserves Layers 1–2 so the guided Q1→Q2 gate goes to Layer 3. Free play keeps its original first-fit rule. O means the PICO-8 circle button (Z). Keep targets still, freeze editing during speech and consume the confirmation release. Reset the starting circuit between lessons unless specified. No score writes. Retry a correct circuit with unlucky sampling without blaming the Pilot.

Follow the pulsing Fireline boxes during dialogue and editing. Read Counts from left to right across the two boxes. Trials hide the boxes. A Link means simultaneous targeting only. Computational-basis correlations alone cannot establish Entanglement.

## Temporary Shot Counts

Only in 05–07, after the Laser, hit effects and result text finish, hold the Field still and hide dialogue for 45 frames at 30 Hz. Center nonzero Counts over the corresponding Glyphs at y=111–115 in existing light gray (6). Use the 3×5 font, up to seven ink pixels per eight-pixel Lane. No panel, blinking, sound or new input. Keep the Fireline visible. Then replace the numbers with a dialogue recap of the actual Counts. Wait for a fresh O. Clear on retry, skip or exit.

Read the same 16 samples used to Fire. Never resample for display. Check 16 alone, 7 and 9, repeated equal splits, 3 and 13 (both visible, only 13 fires), 4 and 12 (both fire). Zero is hidden on the Field and explicit in the recap. Do not show Counts in free play or trials.

## Basic Academy

Reserve basis kets, other measurement bases, interference and inverse circuits for later study. This division adds no menu item.

### 00 · Welcome

> Welcome, Pilot. I'm Daedalus, your Mentor.

> QDaV is the Quantum DaVinci Program.

> Quantum Interference Laser Integrated Network.

> That's QILIN, your Quantum Defense System.

Advance with O. Hold and release without adding H.

### 01 · Glyph

> Look at the Fireline. Each Glyph has three Bits.

> Tall means High. Short means Low.

> Look at the rightmost box. All three Bits are Low.

Highlight the three tall bars, then the three short bars without firing. O confirms.

### 02 · First Run

> Build a circuit in the Composer.

> Press ↑ to Run it empty. Watch the boxed Glyph.

Empty Run. One Laser hits the Core above the three short bars.

### 03 · X Gate

> The Quantum Register holds three Qubits.

> Select Q0. An X Gate flips it.

> Look at the tall bar on the right. Which Bit changed?

Tap X at Q0 and Run. Only the right Bit changes.

### 04 · Navigate

> Each column is a Qubit. Layers grow upward.

> A Slot holds a Gate. Clear Q0 with ↓.

> Move left twice. Flip Q2 to raise the left bar.

Preload X on Q0. Require Clear, move to Q2, X and Run.

### 05 · Measure

> A Shot runs the circuit and measures it once.

> The Classical Register stores the Outcome.

> Its Bits form a Glyph. Count how often all three Bits are Low.

> That Count is 16. Four is the Fire Threshold.

Empty Run. Show 16 under observation, then explain Count and the 4-shot Fire Threshold.

### 06 · Hadamard

> Try a Hadamard Gate on Q0. Tap O.

> Run it. Watch both boxes.

H on Q0. Observe real Counts before naming the state. Do not require 8/8.

### 07 · Sampling

> One Run takes 16 Shots. A Count of 4 fires a Laser.

> Run the same circuit again. Did the Counts change?

Restore H and repeat. Compare actual totals. Accept equal or different splits and either one or two Lasers.

### 08 · Superpose

> H prepared a Superposition. Each Shot gives one Outcome.

> In the Computational Basis, High reads 1 and Low reads 0. The boxed Glyph reads 001, two short bars and one tall bar.

> Compare X with H on Q0.

Run X and H separately. Explain deterministic versus variable predictions. Counts alone do not prove coherence.

### 09 · CNOT

> Controlled NOT flips a target if its control is High.

> Flip Q0. Hold X, tap Left, release X.

> Q0 controls Q1. Aim for 011.

X on Q0 then CX 0→1. Hit 011. This example is separable.

### 10 · Bell State

> Replace X with H. Keep the same CNOT.

> You prepared a Bell State. Q0 and Q1 are entangled.

> Aim for 000 and 011 together.

H0, CX 0→1. Require this preparation and Exact Match. Attribute entanglement to preparation, never to the Link.

### 11 · GHZ State

> Keep the Bell circuit. Add CNOT from Q1 to Q2.

> This is a Greenberger-Horne-Zeilinger State.

> All three Qubits share this GHZ State.

> Aim for 000 (three short bars) and 111 (three tall bars).

Restore Bell grid. Move left to Q1, hold X, tap Left and release. Verify three Layers and both endpoints.

### 12 · Partial

> A Link joins Cores into a Cluster.

> Run empty. Watch the pulse return.

> Now hit both Cores in one Run.

Against 000 and 011, first require PARTIAL and a complete pulse, then an exact hit.

### 13 · Weak

> Try H against 000 alone.

> An extra Laser spreads the power too thin.

> Match the Cluster exactly.

Wait for actual WEAK before explaining it. Retry sampling if needed. Run empty for HIT.

### 14 · Trials

> Three Clusters. No hints. Take your time.

Hide dialogue and Counts. Present 010, then 000 + 100, then 000 + 110. Accept any exact solution.

### 15 · Ready

> Calibration complete, Pilot.

> Press O to start your Mission.

Confirm, wait for release and start Mission at normal speed with a clean grid and BEST intact.

---

<a name="zh-tw"></a>

# Qilin 學院・基礎課程

[English](#english) · [台灣正體中文](#zh-tw)

M2.6.5 驗收版。從 Training 進入 16 課，共 18 個操作步驟。以下為教學設計，卡匣實際精簡英文台詞見 [training.lua](training.lua)。只有 Daedalus 發言，兩張頭像只在對話時出現。第 11 課還原貝爾電路後保留前兩層，讓引導的 Q1→Q2 放在第三層。自由遊玩仍沿用第一個合法位置。O 指圓鍵（鍵盤 Z）。練習目標靜止，對話期間鎖定編輯，確認後等放鍵。除指定承接外，每課重設電路。不寫入分數。電路正確但取樣未達命中條件時，讓玩家重試並說明原因。

對話和編輯期間觀察發射線的脈衝框。兩個目標的次數回顧由左到右讀取。測驗時隱藏框線。連結只表示應同時瞄準，僅靠計算基底的量測相關性無法證明糾纏。

## 暫時顯示取樣次數

只有 05–07 課使用。雷射、命中特效與結果文字結束後，戰場靜止，對話框收起 45 幀（30 Hz 下為 1.5 秒）。只在有出現的符文正上方，以既有淺灰色 6 置中顯示次數，垂直範圍 y=111–115。採 3×5 字型，兩位數用七像素，航道寬八像素。不加底框、閃爍、聲音或按鍵。發射線始終可見。數字消失後由對話回顧實際次數，等玩家重新按 O。重試、跳過或離開時清除。

沿用本次發射的 16 次取樣，顯示時不重新抽樣。驗收單一 16、7 與 9、連續均分、3 與 13（皆顯示，只有 13 發射）、4 與 12（皆發射）。零次只在回顧中說明。自由遊玩和測驗不顯示次數。

## 基礎課程

基底向量記號、其他量測基底、干涉與反向電路留待進階課程，不新增選單項目。

### 00 · Welcome

> 歡迎，駕駛員。我是你的導師 Daedalus。

> 歡迎參加量子達文西計畫 QDaV。

> 認識你的量子防禦系統 QILIN。

按 O 前進，長按後放開不得誤加 H。

### 01 · Glyph

> 看發射線。每個符文有三個位元。

> 長柱為高，短柱為低。

> 看最右框，三個位元都低。

依序框選三長柱與三短柱，不射擊，按 O 確認。

### 02 · First Run

> 在電路編輯器建立電路。

> 按 ↑ 執行空電路，觀察框內的符文。

空電路執行一次，單道雷射命中三短柱上方的核心。

### 03 · X Gate

> 量子暫存器有三個量子位元。

> 在 Q0 放 X 閘翻轉它。

> 看框內右邊的長柱，哪個位元改變了？

在 Q0 短按 X 再執行。僅右側位元改變。

### 04 · Navigate

> 每欄是一個量子位元，電路層由下往上。

> 每格可放一個閘。按 ↓ 清除 Q0。

> 向左兩次，到 Q2 翻轉，瞄準左柱高的符文。

預放 Q0 的 X。先清除，再移到 Q2 放 X 並執行。

### 05 · Measure

> 每次取樣執行電路並量測一次。

> 古典暫存器記錄量測結果。

> 位元組成符文。觀察三個位元都低的結果出現幾次。

> 共 16 次。達到 4 次就會發射。

執行空電路，短暫顯示 16，再解釋出現次數與 4 次發射門檻。

### 06 · Hadamard

> 在 Q0 短按 O 加入 Hadamard 閘。

> 執行，觀察兩個框。

Q0 放 H。先看實際次數，不先說出態名，不要求各 8 次。

### 07 · Sampling

> 每次執行取樣 16 次，達 4 次就發射雷射。

> 再執行相同電路，次數有變嗎？

還原 H 再執行，比較兩次實際結果。相同或不同分布、一道或兩道雷射都可通過。

### 08 · Superpose

> H 製備了疊加態。每次取樣只產生一個結果。

> 在計算基底量測，高記為 1，低記為 0。框內兩短一長，讀作 001。

> 比較 Q0 的 X 和 H。

分開執行 X、H，對照確定與機率預測。次數本身無法證明相干性。

### 09 · CNOT

> 受控反閘在控制端為高時翻轉目標。

> 翻轉 Q0，按住 X、短按左再放開 X。

> Q0 控制 Q1，瞄準 011。

Q0 放 X，再放 CX 0→1，命中 011。此例沒有糾纏。

### 10 · Bell State

> 改用 H 開頭，保留相同 CNOT。

> 這是貝爾態，Q0 和 Q1 已糾纏。

> 同時瞄準 000、011。

以 H0、CX 0→1 製備並完全吻合。糾纏來自製備，並非由連結判定。

### 11 · GHZ State

> 保留貝爾電路，從 Q1 對 Q2 加入 CNOT。

> 三個量子位元形成 GHZ 態。

> 瞄準 000（三短柱）與 111（三長柱）。

還原貝爾電路，左移到 Q1，按住 X、短按左再放開。驗證三層與兩端命中。

### 12 · Partial

> 連結將核心組成群集。

> 執行空電路，觀察脈衝往返。

> 接著在同一次執行命中兩端。

面對 000、011，先觸發 PARTIAL 並等脈衝往返，再完全命中。

### 13 · Weak

> 對單一 000 嘗試 H。

> 多餘雷射分散威力。

> 只打群集所在航道。

真正出現 WEAK 才解說，必要時重取樣。再用空電路命中。

### 14 · Trials

> 三組群集。這次沒有提示，慢慢來。

收起對話與次數。依序出現 010、000 與 100、000 與 110。任何完全命中的解法都可通過。

### 15 · Ready

> 校準完成，駕駛員。

> 按 O 開始任務。

確認並等放鍵，清空電路、保留最高分，以正常速度進入任務。
