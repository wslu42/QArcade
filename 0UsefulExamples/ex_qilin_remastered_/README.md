<a name="english"></a>

# Qilin Remastered · M2.5

[English](#english) · [台灣正體中文](#zh-tw)

[Build the M2.5 cart with Training, Practice and Survival](../qilin-game-framework/modules/README.md#english). The web release uses MicroQiskit Lite. The base source keeps Full and opens Survival.

On [QArcade](https://wslu42.github.io/QArcade/), click Play now and ▶. Choose with ↑↓ and press Z. Training teaches the controls. Press Z for dialogue and release before editing. Practice keeps targets still. Return via Pause → Main Menu. Only Survival saves scores.

Stop descending formations before they reach the eight binary addresses.
Each matching formation scores one kill. Misses accumulate, and the game
continues as the enemies speed up. Beat your saved best across runs.

The key map sits below the Composer. See the [M2 training plan](PLAN.md#english) for lesson details.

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

Read the lanes from **111** on the left to **000** on the right.
Each group of three bars is one address. A tall bar means 1 and a
short bar means 0. The brighter bottom row repeats the same addresses.
Up alone hits 000. Tap X on the starting column and fire for 001.
For a linked 000 and 011 pair, tap O, hold X, tap Left, release X and fire.

Each run takes 16 samples. Every address with four or more samples gets
a laser. A formation must match the entire set of active lanes exactly.
One shot can destroy several identical formations. Hits resolve instantly.
The laser and the six-frame bursts are visual effects only. If no lane qualifies,
the shot produces no beam. Sampling can change the outcome even when you
repeat the same circuit.

Survival starts with mixed formations. The pause menu also offers single,
Hada, Bell, GHZ and random-pair practice families. Changing family resets
the current score. The best score is shared across families.

## Reading a shot

- HIT +N means an exact match. Beams stop at the farthest matching formation.
  Each hit flashes white for three frames before bursting.
- PARTIAL means one end of a linked pair was addressed. The beam stops at the
  struck end. A pulse travels along the link to the yellow endpoint and back.
  Both ends must be hit in the same run.
- EXTRA means a whole formation was covered along with unwanted lanes.
  All beams go dim, reach at most 44 pixels and blink together. Remove the extra lanes.
- MISS means no overlap. NO BEAM means no address reached four samples.

A hit takes priority over mismatch effects. Without a hit, EXTRA takes
priority in the text, and other partially covered pairs can still pulse.
Missed counts formations that escape, not shots that miss.

## Cartridge

This example uses the QArcade single-player 3Qv Controller and embedded
MicroQiskit. Art, label, map, flags, sounds, music and formation patterns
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

# Qilin 重製版・M2.5

[English](#english) · [台灣正體中文](#zh-tw)

在 [QArcade](https://wslu42.github.io/QArcade/) 點「立即試玩」與 ▶，用 ↑↓ 選模式、Z 確認。Training 用 Z 推進對話，放開後再編輯電路。Practice 提供靜止目標。暫停後選 Main Menu 回首頁。只有 Survival 儲存成績。

阻止敵方編隊抵達底部的八個二進位位址。每擊破一組編隊得一分。漏掉的編隊會累計，敵人也會逐漸加速。挑戰自己保存的最高分！

[組裝 M2.5 教學、練習與生存模式卡匣](../qilin-game-framework/modules/README.md#zh-tw)。網頁發行版使用 MicroQiskit Lite。原始卡匣保留 Full，直接進入 Survival。

操作對照表位於電路編輯器下方。課程內容請見 [M2 訓練規劃](PLAN.md#zh-tw)。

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

航道從左側 **111** 排到右側 **000**。每三根柱子表示一個位址，長柱為 1，短柱為 0。底部較亮的一列重複標示相同位址。空電路直接按上會射向 000。在起始欄短按 X 再射擊會射向 001。若要同時命中相連的 000 和 011，先短按 O，按住 X、按一下左、放開 X，再射擊。

每次執行量測 16 次，出現至少 4 次的位址各發出一道雷射。所有啟動的航道必須與編隊完全相符。一次可擊破多組相同編隊。命中立即判定，雷射與六幀爆破只用於視覺回饋。沒有位址達標時不會發射。同一電路重複取樣也可能得到不同結果。

生存模式預設使用混合編隊。暫停選單另有單體、Hada、Bell、GHZ 與隨機雙體練習。切換類型會重設當局分數，各類型共用最高分。

## 判讀射擊結果

- HIT +N 表示完全符合。光束停在最遠的命中編隊，敵人閃白三幀後爆破。
- PARTIAL 表示只命中相連雙體的一端。光束停在該端，脈衝沿連線到黃色端點再返回。兩端需在同一次執行中擊中。
- EXTRA 表示涵蓋整組編隊卻多射了其他航道。全部光束變暗、縮短至最多 44 像素並同步閃爍。請移除多餘航道。
- MISS 表示完全沒對上。NO BEAM 表示沒有位址達到四次。

命中效果優先。未命中時文字優先顯示 EXTRA，其他部分命中的雙體仍可出現脈衝。漏失統計計算逃脫的編隊數，不計算射偏的次數。

## 卡匣

本例使用 QArcade 單人 3Qv 控制器和內嵌 MicroQiskit。美術、封面、地圖、旗標、音效、音樂與編隊樣式來自[原版 Qilin](https://github.com/wslu42/qilin)。儲存庫內的原始檔沒有標頭。原生遊玩請使用另行匯出的卡匣，或在本機副本開頭加上 PICO-8 標準標頭、版本 32 和 Lua 區段標記。

## 致謝與重用

原版素材、框架修改、MicroQiskit 與 AI 協助情形請見[授權範圍與來源](LICENSE_SCOPE.md)和[聲明](NOTICE)。各元件適用的重用條款不同。
