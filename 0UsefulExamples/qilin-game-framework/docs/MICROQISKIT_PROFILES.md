<a name="english"></a>

# MicroQiskit profiles

[English](#english) · [台灣正體中文](#zh-tw)

Keep the original Full source. For a new game using X, H, CX and measurement,
try Lite first. Existing commands default to Full. Neither choice changes
the game's source file or the published web player. Switch back by building
from the original source again with `--profile full` and a fresh output path.

| Capability | Full | Lite |
| --- | --- | --- |
| Registers, X, H, CX, measurement | Yes | Yes |
| counts, memory, expected_counts, statevector | Yes | Yes |
| Y, Z, RX, RY, RZ, initialize, add_circuit | Yes | No |
| Tokens for the embedded engine | 1,230 | 818 |
| Qilin Remastered Survival | 5,367 | 4,955 |
| Qilin Remastered M2.5 with both modules and training.lua | 7,503 | 7,091 |
| M2.5 tokens free | 689 | 1,101 |

## Build and compare

From the framework directory use a licensed PICO-8 executable. Run the
following for Lite and repeat with `full` and a different output filename.
For a plain framework cart, omit the adapter and both module flags on the
assembler. In the budget report, core means the selected engine plus game,
before optional modules.

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/qilin-lite.p8 --profile lite --dialogue --tutorial --adapter ../ex_qilin_remastered_/training.lua --native
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --profile lite --adapter ../ex_qilin_remastered_/training.lua
```

## Compatibility

The assembler verifies the embedded Full engine at the start of the source
against a reviewed SHA-256 digest, normalizing CRLF for comparison only.
All four framework variants and Remastered share it. Changed or unknown
engines require review before regenerating Lite. Preserve upstream notices
and the [license scope](../LICENSE_SCOPE.md). Leave reference carts intact.

Lite removes unused math shims and the initialization and rotation paths.
The assembler checks game and adapter code for common direct uses of removed
APIs. This is a heuristic. Unrelated methods can match, and aliases, dynamic
lookups or raw instructions can evade detection. Use Full for these cases
or when unsure. When the engine changes, review the extraction spans before
updating the digest. Compare seeded measurements, check other outputs used
by the game, and test the actual cart in PICO-8.

<a name="zh-tw"></a>

# MicroQiskit 版本選擇

[English](#english) · [台灣正體中文](#zh-tw)

保留 Full 原始碼。新遊戲若只使用 X、H、CX 與量測，建議先試 Lite。
既有指令預設使用 Full。兩種組裝方式都不會修改遊戲原始檔或已發布的網頁版。
若要切回 Full，請用原始檔搭配 `--profile full`，指定新的輸出檔名重新組裝。

| 功能 | Full | Lite |
| --- | --- | --- |
| 暫存器、X、H、CX、量測 | 支援 | 支援 |
| counts、memory、expected_counts、statevector | 支援 | 支援 |
| Y、Z、RX、RY、RZ、initialize、add_circuit | 支援 | 不支援 |
| 內嵌引擎 tokens | 1,230 | 818 |
| Qilin Remastered 生存模式 | 5,367 | 4,955 |
| Qilin Remastered M2.5 含兩個模組與 training.lua | 7,503 | 7,091 |
| M2.5 剩餘 tokens | 689 | 1,101 |

## 組裝與比較

在框架目錄使用已授權的 PICO-8 執行檔。先依下列指令量測 Lite，再改用 `full` 與另一個輸出檔名比較。
若只組裝基礎框架，可省略組裝指令的轉接程式與兩個模組選項。報告的 core 指所選引擎加上遊戲本體，未含選配模組。

```sh
python tools/assemble_modules.py ../ex_qilin_remastered_/ex_qilin_remastered.p8 .qilin-cache/qilin-lite.p8 --profile lite --dialogue --tutorial --adapter ../ex_qilin_remastered_/training.lua --native
python tools/check_module_budget.py /path/to/pico8 ../ex_qilin_remastered_/ex_qilin_remastered.p8 --profile lite --adapter ../ex_qilin_remastered_/training.lua
```

## 相容性

組裝工具會比對檔案開頭 Full 引擎的 SHA-256 摘要，僅在比對時統一換行格式。
現有四種框架與 Remastered 使用相同引擎。若引擎已修改或無法辨識，需先檢視差異再產生 Lite。
保留上游聲明與[授權範圍](../LICENSE_SCOPE.md)，歷史參考卡匣維持原樣。

Lite 移除未使用的數學相容函數、自訂初始態與旋轉閘相關程式。
工具會檢查遊戲與轉接程式中常見的直接呼叫。名稱相同的其他方法可能誤判，別名、動態查找或直接寫入指令可能漏判。
這些情況或無法確定時請選 Full。引擎更新後，先核對擷取範圍再更新摘要。
以相同亂數種子比較量測結果，核對遊戲使用的其他輸出，並用 PICO-8 實測卡匣。
