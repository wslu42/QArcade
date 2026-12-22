<a name="english"></a>

# QArcade terminology standard

[English](#english) · [台灣正體中文](#zh-tw)

Version 1.0 · English is canonical. Taiwan Traditional Chinese is the translation language.
Glyph is confirmed as 符文. Other translations are proposals. Use full names on introduction, then abbreviations or inline symbols where space is tight.

| Term | Definition |
| --- | --- |
| Glyph | Visual encoding of a classical register bitstring, including possible values shown before measurement. |
| Bit | Classical register bit; constituent of a Glyph. |
| High / Low | Tall/short visual bit levels, corresponding to 1/0. |
| Glyph System | Shared visual encoding system for classical register bitstrings. |
| Qubit | Quantum information unit. |
| Quantum Register | Collection of qubits. |
| Classical Register | Collection of classical bits. |
| Composer | Quantum circuit editing interface. |
| Gate | Quantum operation and its interface symbol. |
| Layer | Circuit layer. |
| Slot | Editable position within a circuit. |
| Run | Player action executing the circuit. |
| Measure | Quantum measurement operation. |
| Shot | One circuit execution and measurement sample. |
| Outcome | Classical result of a shot. |
| Count | Number of shots producing a particular outcome. |
| Computational Basis | Basis labeled by binary strings. |
| Superposition | Coherent linear combination of quantum states. |
| Entanglement | Nonseparability of a composite quantum state. |

## Glyph System

A Glyph labels a possible classical value or a measured Outcome. Background and active Glyphs use the same name. No amplitude or phase is encoded. Reading a Glyph does not establish a measurement or identify a complete quantum state.

Use classical indices c0 through c(n−1), with c0 least significant. Write strings high to low, c(n−1)…c0, preserving leading zeros. Follow the actual measurement mapping. Only a direct mapping makes q0 correspond to c0. Display order is game-specific. For example, Qilin places value 7 at the far left and 0 at the far right.

Share register, gate, Composer, sampling and rendering concepts across games. Keep combat and story language within each series. Preserve stable identifiers. Review definition changes in a documentation PR. See [Qilin decisions](../../0UsefulExamples/ex_qilin_remastered_/README.md#english).

---

<a name="zh-tw"></a>

# QArcade 術語標準

[English](#english) · [台灣正體中文](#zh-tw)

版本 1.0。英文為定義依據，官方翻譯語言為台灣正體中文。Glyph 已定名為符文，其餘譯名待審。
首次介紹使用全名，之後可依空間使用縮寫或行內符號。

| 英文 | 正體中文 | 定義 |
| --- | --- | --- |
| Glyph | 符文 | 古典暫存器位元字串的視覺編碼，也可在量測前標示可能的結果。 |
| Bit | 位元 | 組成符文的古典位元。 |
| High / Low | 高／低 | 長柱與短柱，分別表示 1 與 0。 |
| Glyph System | 符文系統 | 呈現古典位元字串的共用視覺系統。 |
| Qubit | 量子位元 | 量子資訊的基本單位。 |
| Quantum Register | 量子暫存器 | 一組量子位元。 |
| Classical Register | 古典暫存器 | 一組古典位元。 |
| Composer | 電路編輯器 | 編輯量子電路的介面。 |
| Gate | 量子閘 | 量子操作及其介面圖示。 |
| Layer | 電路層 | 電路中的一層。 |
| Slot | 編輯位置 | 可放置量子閘的位置。 |
| Run | 執行 | 玩家啟動電路的操作。 |
| Measure | 量測 | 進行量子量測。 |
| Shot | 單次取樣 | 執行電路並量測一次。 |
| Outcome | 量測結果 | 一次取樣得到的古典結果。 |
| Count | 出現次數 | 某一結果出現的次數。 |
| Computational Basis | 計算基底 | 由二進位字串標記的基底。 |
| Superposition | 疊加態 | 量子態的相干線性組合。 |
| Entanglement | 量子糾纏 | 複合量子態不可分離的性質。 |

## 符文系統

符文可標示可能的古典值或已量測的結果，背景與作用中的符文同名。符文不含振幅與相位，單看符文無法確認量測已發生，也無法還原完整量子態。

古典位元由 c0 編號到 c(n−1)，c0 為最低位。字串由高位到低位寫成 c(n−1)…c0，保留前導零。依實際量測對應填入，只有直接對應時 q0 才對應 c0。畫面排列由遊戲決定，例如 Qilin 左端為 7，右端為 0。

跨遊戲共用暫存器、量子閘、電路編輯器、取樣與繪製概念。戰鬥與世界觀用語由各系列定義。保留穩定的程式識別名稱。定義變更透過文件 PR 審查。參閱 [Qilin 決策](../../0UsefulExamples/ex_qilin_remastered_/README.md#zh-tw)。
