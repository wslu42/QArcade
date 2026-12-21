<a name="english"></a>

# <Working title> design brief

[English](#english) · [台灣正體中文](#zh-tw)

- Creator and intended players — <names, solo or multiplayer, experience>
- One turn — <player action, measurement, visible consequence>
- Base — <framework path, revision, variant and reason>
- Token plan (optional) — <current + estimated change = total, remaining out of 8,192>
- Constraints — <qubits, depth, bit order, shots, reserved buttons>
- Layout — <128×128 regions, contrast, timing and feedback>
- State — <what persists during editing, after Run and on reset>
- Outcomes — <success, partial, unstable, loss and retry behavior>
- Scope — <first playable milestone and explicit exclusions>
- Sources — <original, reused and generated components, permission gaps>
- Collaboration — <AI tasks, human reviewer, publication boundaries>

## Acceptance tests

| Starting state | Inputs | Expected display and state |
| --- | --- | --- |
| Empty grid | <run> | <baseline> |
| Deterministic | <sequence> | <exact outcome> |
| Sampled | <sequence and repeats> | <allowed outcomes> |
| Failure | <sequence> | <feedback and recovery> |
| Completion | <hold, release, restart> | <reset and no stray input> |

---

<a name="zh-tw"></a>

# 〈暫定名稱〉遊戲設計簡報

[English](#english) · [台灣正體中文](#zh-tw)

- 創作者與目標玩家 — 〈姓名、單人或多人、經驗〉
- 一回合 — 〈操作、量測、畫面反應〉
- 基底 — 〈框架路徑、版本、變體與理由〉
- Token 預算（選填）— 〈目前用量＋預估增減＝總量，距離 8,192 還剩多少〉
- 限制 — 〈量子位元數、深度、位元順序、量測次數、保留按鍵〉
- 版面 — 〈128×128 區域、對比、時序與回饋〉
- 狀態 — 〈編輯時、執行後、重設後保留的內容〉
- 結果 — 〈成功、部分符合、不穩定、失敗與重試〉
- 範圍 — 〈第一個可玩版本及明確排除項目〉
- 來源 — 〈原創、重用、生成元件與缺少的許可〉
- 協作 — 〈AI 工作、人工審查者、發布權限〉

## 驗收測試

| 起始狀態 | 輸入 | 預期畫面與狀態 |
| --- | --- | --- |
| 空電路 | 〈執行〉 | 〈基準結果〉 |
| 確定性結果 | 〈順序〉 | 〈確切結果〉 |
| 取樣 | 〈順序及重複次數〉 | 〈允許結果〉 |
| 失敗 | 〈順序〉 | 〈回饋與復原〉 |
| 完成 | 〈按住、放開、重玩〉 | 〈重設且無多餘輸入〉 |
