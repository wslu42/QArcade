<a name="english"></a>

# Qilin Remastered · M2.6.5

[English](#english) · [台灣正體中文](#zh-tw)

[Build the M2.6.5 cart with Training, Practice and Survival](../qilin-game-framework/modules/README.md#english). The web release uses MicroQiskit Lite. The base source keeps Full and opens Survival.

On [QArcade](https://wslu42.github.io/QArcade/), click Play now and ▶. Choose with ↑↓ and press Z. Training teaches the controls. Press Z for dialogue and release before editing. Practice keeps targets still. Return via Pause → Main Menu. Only Survival saves scores.

Stop descending Clusters before they reach the Fireline.
Each matching Cluster scores one kill. Misses accumulate, and the game
continues as the enemies speed up. Beat your saved best across runs.

The key map sits below the Composer. See the [M2 training plan](PLAN.md#english) for lesson details.

Select **Training** for Academy lessons 00–15 (18 Runs). Daedalus speaks and the Pilot listens. The portraits disappear for controls and firing. Lessons 05–07 show nonzero Counts above the Fireline for 1.5 seconds before recapping the actual sample. See [portrait provenance](LICENSE_SCOPE.md).

## Play

Use the PICO-8 buttons. The selected column starts on the right, at the
least significant bit. The character marks the selected column. Build
from the bottom row up to three depths. The right sidebar shows the
controls and temporarily displays feedback above the grid.

| Input | Action |
| --- | --- |
| Left / Right | Select a qubit |
| Tap X / O | Append X / H on release |
| Hold X, then Left / Right | Cycle the CNOT target. Release X to commit, or return to the control to cancel |
| Up | Sample, fire once and clear the grid while keeping the cursor |
| Down | Clear the selected qubit |
| O + X | Reserved |
| Pause menu | Restart (O confirms, X cancels), or change enemy family and start a new run |

## Aim

Each Lane in the Field has one [Glyph](../../docs/terminology/README.md#english). Read three Bits from left to right. Tall is High and short is Low. The Fireline repeats the same Glyphs. Up alone targets the three short bars on the right. X on Q0 raises the right bar. For the pair with all bars short and the two right bars tall respectively, tap O, hold X, tap Left, release X and press Up.

One Run takes 16 Shots. Measure once per Shot. Each Outcome adds one to its Count. Fire one Laser per Lane reaching the Fire Threshold of four. A Cluster contains one or more Cores. A Link requires hitting both in one Run. It makes no claim about Entanglement.

## Reading the result

In priority order, with the same resolution rules as M2.5, M2.6.5 Lite displays

- HIT for an Exact Match of Laser and Cluster Lanes. Survival adds +N for all identical matches. Lasers stop at the farthest match. A three-frame flash precedes the six-frame burst.
- NO LASER when all Counts fall below four.
- WEAK when a whole Cluster is covered with extra Lasers. All Lasers shorten and flicker.
- PARTIAL when only part of a Cluster is covered. The Laser stops at the Core and a pulse travels along the Link and back.
- MISS when Lasers overlap no Core.

Effects follow instant resolution. Survival starts mixed. Changing to single, Hada, Bell, GHZ or random pairs resets the current score and keeps the shared best.

## Series decisions

Choose Training on [QArcade](https://wslu42.github.io/QArcade/) to play the [Academy course](ACADEMY.md#english) in M2.6.5 Lite. WEAK and NO LASER replace EXTRA and NO BEAM.

| ID | Approved decision |
|---|---|
| A1 | Glyph: visual representation of classical register bitstring. |
| A2 | Bit: classical register bit. |
| A3 | High / Low correspond to 1 / 0. |
| A4 | Glyph = 符文. |
| A5 | Glyph System is the shared visual encoding system. |
| A6 | Background and Fireline Glyphs use the same name. |
| A7 | Unified internal bit order; external arrangement game-specific. |
| B1 | Field. |
| B2 | Lane. |
| B3 | Fireline. |
| B4 | Core. |
| B5 | Cluster, including single-Core clusters. |
| B6 | Link; not necessarily entanglement. |
| C1 | Composer. |
| C2 | Qubit / Bit; Quantum Register / Classical Register. |
| C3 | Gate for operation and interface symbol. |
| C4 | Layer / Slot. |
| C5 | Run / Measure / Fire. |
| C6 | Shot / Outcome / Count. |
| D1 | Laser. |
| D2 | Fire Threshold. |
| D3 | Exact Match. |
| D4 | Result-oriented: HIT, PARTIAL, WEAK, MISS, NO LASER; cancel additional energy diagnostics. |
| D5 | Combat effects use developer descriptions only. |
| D6 | Separate game and quantum-state classifications. |
| E1 | QILIN: Quantum Interference Laser Integrated Network; Quantum Defense System. |
| E2 | QDaV: Quantum DaVinci Program; quantum operator training program. |
| E3 | Daedalus: Mentor. |
| E4 | Pilot. |
| E5 | Academy / Simulator / Mission. |
| F1 | Glyph/Bit → Classical Register/Measurement → Computational Basis; basis ket introduced later. |
| F2 | High/Low before 0/1. |
| F3 | Operate H and observe before introducing Superposition. |
| F4 | X → H/Superposition → CNOT → Bell/Entanglement → GHZ; basic and advanced Academy separated. |
| F5 | Shot → Outcome → Count → Fire Threshold. |
| F6 | Hybrid educational language. |
| G1 | Semantic consistency; portable technical code naming; player vocabulary consistent within series. |
| G2 | Shared quantum-information and Composer terminology; series-specific combat and worldbuilding. |
| G3 | English canonical; official Traditional Chinese translations. |
| G4 | Full names first; abbreviations or inline symbols later. |
| G5 | Documentation through branch and PR; implementation separately scheduled. |

## Cartridge

This example uses the QArcade single-player 3Qv Controller and embedded
MicroQiskit. Original art, label, map, flags, sounds, music and formation patterns
come from the [original Qilin](https://github.com/wslu42/qilin).
The repository source is headerless. For native play, use the separate
PICO-8 export or prepend the standard PICO-8 header, version 32 and
the Lua section marker to a local copy.

## Credits and reuse

See [license scope and sources](LICENSE_SCOPE.md) and [notices](NOTICE) for
original Qilin assets, framework changes, MicroQiskit and AI assistance.
The game includes components with different reuse terms.

---

<a name="zh-tw"></a>

# Qilin 重製版・M2.6.5

[English](#english) · [台灣正體中文](#zh-tw)

在 [QArcade](https://wslu42.github.io/QArcade/) 點「立即試玩」與 ▶，用 ↑↓ 選模式、Z 確認。Training 用 Z 推進對話，放開後再編輯電路。Practice 提供靜止目標。暫停後選 Main Menu 回首頁。只有 Survival 儲存成績。

阻止敵方群集抵達發射線。每擊破一組群集得一分。漏掉的群集會累計，敵人也會逐漸加速。挑戰自己保存的最高分！

[組裝 M2.6.5 教學、練習與生存模式卡匣](../qilin-game-framework/modules/README.md#zh-tw)。網頁發行版使用 MicroQiskit Lite。原始卡匣保留 Full，直接進入 Survival。

操作對照表位於電路編輯器下方。課程內容請見 [M2 訓練規劃](PLAN.md#zh-tw)。

在 **Training** 進入學院 00–15 課，共 18 個操作步驟。Daedalus 發言，Pilot 聆聽，操作和射擊時收起頭像。第 05–07 課在發射線上方顯示非零次數 1.5 秒，再回顧實際取樣。參閱[頭像來源](LICENSE_SCOPE.md)。

## 操作

從最右側的最低有效位元開始，角色標示目前選取的欄位。電路由下往上建立，最多三層。右側顯示按鍵提示，射擊結果會短暫出現在電路上方。

| PICO-8 按鍵 | 動作 |
| --- | --- |
| 左／右 | 選擇量子位元 |
| 短按 X／O | 放開時加入 X／H 閘。網頁版鍵盤預設以 Z 對應 O |
| 按住 X 再按左／右 | 循環選擇 CNOT 目標，放開 X 確認，回到控制位元可取消 |
| 上 | 量測並射擊一次，清空電路但保留游標位置 |
| 下 | 清除選取的量子位元 |
| O + X | 保留組合鍵 |
| 暫停選單 | 重新開始（O 確認、X 取消），或切換敵人類型並開新局 |

## 瞄準

戰場每條航道對應一個[符文](../../docs/terminology/README.md#zh-tw)。由左至右讀三個位元，長柱為高，短柱為低。發射線重複相同符文。直接按 ↑ 瞄準最右方三短柱。在 Q0 放 X 可使右柱變高。要同時打三短柱與右兩柱高的目標，短按 O、按住 X、短按左、放開 X 再按 ↑。

每次執行取樣 16 次，每次量測得到一個結果，該結果累計一次。達到四次發射門檻的航道各發射一道雷射。一個群集包含一個以上核心。連結要求同一次執行命中兩端，與糾纏判定無關。

## 判讀射擊結果

M2.6.5 Lite 維持 M2.5 判定順序。

- HIT 表示雷射航道與群集完全吻合。Survival 的 +N 計入所有相同群集。雷射停在最遠命中處，閃白三幀後爆破六幀。
- NO LASER 表示沒有航道達到四次。
- WEAK 表示涵蓋整組但雷射過多，所有雷射縮短並閃爍。
- PARTIAL 表示只涵蓋部分核心。雷射停在核心，脈衝沿連結往返。
- MISS 表示雷射未碰到任何核心。

判定立即生效，動畫隨後播放。Survival 預設混合群集。切換單體、Hada、Bell、GHZ 或隨機配對時重設當局得分，保留共用最高分。

## 系列決策

在 [QArcade](https://wslu42.github.io/QArcade/) 選 Training 即可試玩 M2.6.5 Lite 的[學院課程](ACADEMY.md#zh-tw)。WEAK 與 NO LASER 取代 EXTRA 與 NO BEAM。

- A1–7　符文表示古典位元字串，長短柱對應高低與 1、0。背景和發射線共用符文系統。位序統一，排列由遊戲決定。
- B1–6　戰場、航道、發射線、核心、群集與連結依上文定義。
- C1–6　電路編輯器分層設格放置量子閘。區別量子與古典暫存器、執行與量測、取樣與結果次數。
- D1–6　使用上述五種結果，不增設能量診斷。特效描述供開發使用，敵人類別與量子態分開。
- E1–5　QILIN 為量子防禦系統。量子達文西計畫 QDaV 由導師 Daedalus 指導駕駛員。預定模式為學院、模擬器與任務。
- F1–6　先操作與觀察，再介紹術語。基礎課由 X、H 到受控反閘、貝爾態與 GHZ 態，進階另列。
- G1–5　共用量子與編輯器術語，世界觀由系列定義。英文為準，附台灣正體中文。先全名後縮寫。文件透過分支與 PR 審查，實作另排。

## 卡匣

本例使用 QArcade 單人 3Qv 控制器和內嵌 MicroQiskit。原有美術、封面、地圖、旗標、音效、音樂與群集樣式來自[原版 Qilin](https://github.com/wslu42/qilin)。儲存庫內的原始檔沒有標頭。原生遊玩請使用另行匯出的卡匣，或在本機副本開頭加上 PICO-8 標準標頭、版本 32 和 Lua 區段標記。

## 致謝與重用

原版素材、框架修改、MicroQiskit 與 AI 協助情形請見[授權範圍與來源](LICENSE_SCOPE.md)和[聲明](NOTICE)。各元件適用的重用條款不同。
