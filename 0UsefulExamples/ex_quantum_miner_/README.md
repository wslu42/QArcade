<a name="english"></a>
# Quantum Miner M1

[English](#english) · [台灣正體中文](#zh-tw)

Two players race for 180 seconds in one Crystal Cavern. Read the three bars below each deposit from left to right as q2, q1, q0. Tall means 1. The rows are 000 001 011 010 and 100 101 111 110. The rightmost circuit column starts selected (q0). Higher score wins. Equal scores draw.

## Controls

| Action | P1 right | P2 left, native |
|---|---|---|
| Select | Left / Right | S / F |
| Run / clear selected qubit | Up / Down | E / D |
| H / X | Z / X or N / M | W / Q |
| Start or replay | Z or N | W |

Release H or X to place it. Hold X and move sideways to pick a cyclic CX target, then release X. The selected qubit is the control. Clear removes gates involving the selected qubit. Run submits the circuit and immediately empties all three columns for that player, even on a miss. The selected qubit and the other player’s grid stay put. Each simulation starts at 000. O+X is reserved. Release all buttons after start or replay. Native KEYCONFIG can differ. The QArcade PVP web host swaps P2 H / X to Q / W. This build is local.

## Academy

Choose Academy with Up/Down (P2 E/D). The player confirming with O (P1 Z or P2 W) takes all six untimed lessons. Text reveals at twice Qilin's speed. Press O to show the whole page, then release and press again when the green O appears in the lower right. Release all buttons before editing. Pause → Main Menu leaves either mode. In a duel, O on the result screen starts a rematch.

| Chapter | Steps | Practice |
|---|---|---|
| Read the rock | 1 | Compare 111 and 000. Run empty. |
| Sapphire | 2–3 | X0, then clear a separate prefilled X0 and try X1. |
| Single ruby | 4 | X0 among four rubies. |
| Sampling | 5–8 | Build H0 twice, switch to H1, then test the blue limit with H0. |
| Bell | 9–11 | X0 and CX(0,1), empty partial hit, then H0 and CX(0,1). |
| GHZ and trials | 12–15 | H0, CX(0,1), CX(0,2). Solve three new targets without gate hints. |

For CX(0,2), hold X at q0, tap Left twice and release X. The first twelve exercises check the prescribed gates. The trials allow alternative solutions. Pilot shows nonzero counts for 45 frames using the same 16 shots. A correct circuit can miss due to sampling. Rebuild after every Run, including retries. Pause → Retry Step repeats the briefing. Training never changes duel scores. Assemble with dialogue, tutorial and the adapter below.

## Scoring

Each Run samples 16 shots. An address counts if measured at least four times. Match the entire set of qualifying addresses. Empty, extra, mixed or invalid targets score zero. Samples can fluctuate. This scoring rule does not certify entanglement.

| Ore | Valid hit | Points |
|---|---|---|
| Sapphire, blue | One address only | 1 |
| Ruby, red | One, or any two current rubies differing in one bit | 1 or 2 |
| Bell, orange | Both linked addresses, two different bits | 4 |
| GHZ, yellow | Both linked addresses, three different bits | 6 |

Try X0 for 001. Add H1 to target 001 and 011 together. If both hold rubies, counts of 9 and 7 give two points, even across spawn pairs. Taking one leaves the other. No bonus. For Bell 001/100 try X0, H2, CX(2,0). For GHZ 001/110 use X0, H2, CX(2,1), CX(2,0). Simultaneous hits score independently on one snapshot. Each ore disappears once.

Four rubies and a sapphire open the round. Bell becomes eligible after 60 seconds, GHZ after 120. Ordinary ores last 24 seconds and linked ores 36. An orange bar warns of expiry. Refill delay is fixed at removal and increases each minute (1, 1.5, 2 seconds). In the final minute refills stop at four live deposits instead of five. Existing deposits remain until mined or expired. Bell and GHZ separately avoid their previous pair whenever another legal pair is free. A pair may wait for room.

Each address needs at least four shots. One qualifying address gives a steel BASE blade. Two give red and pink HADA blades (including Bell), or yellow and orange GHZ blades if all three bits differ. Three or four leave stationary gray dotted outlines. No pickaxe appears below threshold. The head center and handle are blue for P1 and pink for P2. In a duel, only scored ore flashes and breaks apart. Scoring is immediate, so you can keep editing during the swing.

Bell and GHZ have moving highlights and two or three flowing strands respectively. Only GHZ emits gold particles. Map rows 0–16 hold path coordinates, wave offsets and light colors.

## Build and credits

From the framework folder, choose an unused output filename. Open the resulting cart in PICO-8.

```sh
python tools/assemble_modules.py ../ex_quantum_miner_/ex_quantum_miner.p8 Quantum-Miner-M1.p8 --profile lite --dialogue --tutorial --adapter ../ex_quantum_miner_/academy.lua --native
```

Pilot is the requester-supplied 32×32 portrait from [Qilin Remastered](../ex_qilin_remastered_/LICENSE_SCOPE.md), sprite 132, used here at the requester's direction. No standalone reuse license is granted.

Derived from QArcade's Qilin 3Qv PVP. The source retains Full MicroQiskit (IBM, Apache-2.0, embedded notices). Lite is selected at assembly. See [framework scope](../qilin-game-framework/LICENSE_SCOPE.md), [example scope](../LICENSE_SCOPE.md) and [NOTICE](../../NOTICE). Game-specific code, V5 artwork and original sound effects remain reserved pending review. Codex assisted with code, pixel art, tests and documentation under human design direction.

<a name="zh-tw"></a>
# Quantum Miner M1｜量子採礦

[English](#english) · [台灣正體中文](#zh-tw)

兩人共用一座晶洞，180 秒內得分高者獲勝，同分平手。礦床下方三柱由左至右為 q2、q1、q0，長柱代表 1。上排為 000 001 011 010，下排為 100 101 111 110。開局選取電路最右欄 q0。

## 操作

| 動作 | P1 右側 | P2 左側，本機 |
|---|---|---|
| 選擇量子位元 | 左右鍵 | S / F |
| 執行 / 清除所選位元 | 上下鍵 | E / D |
| H / X | Z / X 或 N / M | W / Q |
| 開始或重玩 | Z 或 N | W |

放開 H 或 X 才會加入閘。按住 X 並左右循環選取目標，再放開即可加入 CX，原選取位元為控制端。清除會移除涉及所選位元的閘。送出電路後立即清空該玩家的全部三欄，未命中也一樣。保留所選位元，不影響另一位玩家。每次都從 000 模擬。O+X 為保留組合。開始或重玩後請放開所有鍵。本機可透過 KEYCONFIG 改鍵。QArcade 雙人網頁版將 P2 的 H / X 對調為 Q / W。本版僅供本機驗收。

## Academy 課程

在選單用上下鍵（P2 用 E/D）選 Academy。按 O 確認的玩家（P1 Z 或 P2 W）負責六堂不限時練習。以 Qilin 兩倍速度逐字顯示。按 O 可立即顯示整頁，對話框右下角亮起綠色 O 後，放開再按即可繼續。放開所有鍵後再操作。兩種模式都能從暫停選單選 Main Menu 返回。對戰結算後按 O 再戰。

| 章節 | 步驟 | 操作 |
|---|---|---|
| 讀三柱 | 1 | 比較 111、000，空電路執行。 |
| 藍寶石 | 2–3 | X0。下一題先清除教練另行預置的 X0，再試 X1。 |
| 紅寶石單採 | 4 | 在四顆紅礦中用 X0 單採。 |
| 取樣與雙採 | 5–8 | 兩次自行建立 H0，再試 H1，最後用 H0 驗證藍礦限制。 |
| Bell 連線 | 9–11 | X0 與 CX(0,1)、空跑只中一端、H0 與 CX(0,1)。 |
| GHZ 與測驗 | 12–15 | H0、CX(0,1)、CX(0,2)，最後三題沒有閘提示。 |

在 q0 按住 X，向左點兩次再放開 X 即為 CX(0,2)。前 12 步核對指定閘與層次，測驗可用其他解法。Pilot 將同一批 16 次量測中非零的次數顯示 45 幀。電路正確也可能因抽樣不足而未命中。每次執行後都要重新搭建，包括重試。暫停選單的 Retry Step 可重新查看說明。練習不計入對戰。組裝時需加入對話、教學模組及轉接程式。

## 計分

每次執行量測 16 次，出現至少 4 次才算有效落點。所有有效落點都要符合一條規則。無落點、落空、多餘、混合或不合法組合均得 0 分。抽樣可能波動，計分結果不能證明量子糾纏。

| 礦種 | 有效命中 | 分數 |
|---|---|---|
| 藍寶石 | 僅限一顆 | 1 |
| 紅寶石 | 一顆，或場上任意兩顆相差一個位元的紅寶石 | 1 或 2 |
| Bell 橘礦 | 同時命中相差兩個位元的連線雙礦 | 4 |
| GHZ 黃金礦 | 同時命中相差三個位元的連線雙礦 | 6 |

X0 瞄準 001，再加入 H1 可採 001 與 011。若兩處皆為紅寶石，量測為 9 次與 7 次，跨生成組合也得 2 分。單採後另一顆保留，雙採無額外加分。Bell 001/100 可用 X0、H2、CX(2,0)。GHZ 001/110 可用 X0、H2、CX(2,1)、CX(2,0)。同幀依同一盤面各自計分，重疊礦石只移除一次。

開局四紅一藍。經過 60 秒可生成 Bell，120 秒後開放 GHZ。普通礦維持 24 秒，連線礦維持 36 秒。橘色短線提示即將消失。補位延遲由礦石離場時間決定，三個階段依序為 1、1.5、2 秒。最後一分鐘補位上限由五顆降至四顆，既有礦石保留至採走或到期。Bell 與 GHZ 各自避免連續生成在相同的一對地址。若僅有上一組合法，仍允許重複，雙礦可能等候足夠空位。

每個地址至少量測到四次才達標。一個地址達標時，BASE 鎬刃呈鐵灰色。兩個地址達標時，若三個位元都相異，使用黃橙色 GHZ，其他組合（含 Bell）使用紅粉色 HADA。三或四個地址達標時只留下靜止的淡灰色點狀殘影。沒有地址達標時不出鎬。鎬頭中央與整段握柄採用隊色，P1 亮藍，P2 粉紅。對戰時只有得分的礦石會閃白、碎落。分數立即結算，揮鎬時可繼續編輯電路。

Bell 和 GHZ 礦體都會反光，分別以雙股和三股光絲相連。只有 GHZ 礦體和連線會發出金色粒子。地圖第 0–16 列存放連線座標、波形與脈衝配色。

## 組裝與來源

在框架目錄執行下列指令，輸出檔名需尚未使用。以 PICO-8 開啟產生的卡匣。

```sh
python tools/assemble_modules.py ../ex_quantum_miner_/ex_quantum_miner.p8 Quantum-Miner-M1.p8 --profile lite --dialogue --tutorial --adapter ../ex_quantum_miner_/academy.lua --native
```

Pilot 為使用者提供並指定使用的 [Qilin Remastered](../ex_qilin_remastered_/LICENSE_SCOPE.md) 32×32 頭像，起始編號 132。未另授予獨立使用權。

衍生自 QArcade 的 Qilin 3Qv PVP。原始碼保留 Full MicroQiskit（IBM，Apache-2.0，內含原始聲明），組裝時選 Lite。詳見[框架範圍](../qilin-game-framework/LICENSE_SCOPE.md)、[範例範圍](../LICENSE_SCOPE.md)與 [NOTICE](../../NOTICE)。遊戲專屬程式、V5 美術及原創音效保留權利，待審查。由人類主導設計，Codex 協助程式、像素繪製、測試及文件。
