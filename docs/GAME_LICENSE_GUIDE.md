<a name="english"></a>

# Game licensing and source records

[English](#english) · [台灣正體中文](#zh-tw)

Start with [LICENSE](../LICENSE), [NOTICE](../NOTICE), the
[examples scope](../0UsefulExamples/LICENSE_SCOPE.md) and the nearest
scope for **each** source and destination. This checklist records decisions.
It grants no rights and does not change the project's terms.

## Inventory before publishing

| Material | What to establish |
| --- | --- |
| Framework | Match the exact path and portions to the [framework scope](../0UsefulExamples/qilin-game-framework/LICENSE_SCOPE.md). Preserve the applicable [Apache license](../LICENSE-CODE), notices and modification history. Separate reserved demo levels, scoring, mission, response and completion material even inside a single cartridge. |
| Simulator | Preserve embedded MicroQiskit attribution to IBM 2020 and upstream Apache terms. Check the actual revision for additional credits including the [jpjacobs answer](https://stackoverflow.com/a/9080080) used in as_bits and its [CC BY-SA 3.0 terms](https://creativecommons.org/licenses/by-sa/3.0/). Resolve adaptation and distribution obligations before sharing. |
| Existing games | Study Photon Runner for design ideas. Obtain specific permission before copying its implementation or assets unless an applicable license already permits the use. Confirm historical fixes with rights holders. |
| Your work | Identify authors of gameplay, writing, levels, art and sound separately. Agree on code and content terms with maintainers before submission. Read [CONTRIBUTING](../CONTRIBUTING.md) for the scope of Apache section 5. |
| External or generated work | Include fonts, embedded sprite ranges, map, SFX, music and screenshots. Record tool assistance, source inputs, permissions, modifications and human review. Check branding separately. |

For an example of mixed sources, compare the Qilin Remastered
[scope](../0UsefulExamples/ex_qilin_remastered_/LICENSE_SCOPE.md) and
[notices](../0UsefulExamples/ex_qilin_remastered_/NOTICE). Its upstream
MIT text belongs with the material it covers. Do not transfer that label
to an unrelated cartridge.

## Record the decision

1. Start a [scope record](../templates/game/LICENSE_SCOPE.md). Use one row
   per component, including embedded sections. Pin the source URL and
   version or commit. Record your edits and where permission is documented.
2. Prepare [notices](../templates/game/NOTICE) where applicable. Include
   required license texts and retain original notices. Check that a
   standalone download would also carry what it needs.
3. If ownership, compatibility or redistribution is unclear, keep that
   material private, replace it with cleared work or obtain written terms.
   Credit alone cannot resolve missing permission. Keep private correspondence
   out of Git.
4. Link the scope from your player README. Summarize significant AI use,
   human review and any NOTICE changes in the [PR](GAME_CONTRIBUTION_GUIDE.md).
   A public fork, passing check or PR does not supply missing permissions.

---

<a name="zh-tw"></a>

# 遊戲授權與來源紀錄

[English](#english) · [台灣正體中文](#zh-tw)

逐一查閱來源與目的地適用的 [LICENSE](../LICENSE)、[NOTICE](../NOTICE)、[範例授權範圍](../0UsefulExamples/LICENSE_SCOPE.md)與最近一層的授權說明。本清單只記錄決定，不授予權利，也不變更專案條款。中文僅供理解，請以適用的原始條款為準。

## 公開前清點素材

| 項目 | 應確認事項 |
| --- | --- |
| 框架 | 逐一路徑與程式區段核對[框架授權範圍](../0UsefulExamples/qilin-game-framework/LICENSE_SCOPE.md)。保留適用的 [Apache 授權](../LICENSE-CODE)、聲明與修改紀錄。同一卡匣內保留權利的示範關卡、計分、任務、回饋與破關內容也要分開列出。 |
| 模擬器 | 保留內嵌 MicroQiskit 的 IBM 2020 署名及上游 Apache 條款。核對實際版本的其他來源，包括 as_bits 採用的 [jpjacobs 回答](https://stackoverflow.com/a/9080080)與 [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) 條款。分享前釐清改作與散布義務。 |
| 既有遊戲 | 可從 Photon Runner 學習設計。複製程式或素材前，除非適用授權已允許，須另取得許可。修改歷史作品請向權利人確認。 |
| 自有作品 | 分別列出玩法、文字、關卡、美術與音效作者。提交前與維護者議定程式和內容條款。Apache 第 5 條適用範圍見 [CONTRIBUTING](../CONTRIBUTING.md)。 |
| 外部或生成素材 | 包含字型、精靈圖編號範圍、地圖、音效、音樂和截圖。記錄工具協助、輸入來源、許可、修改及人工審查。另查品牌使用權。 |

混合來源可參考 Qilin Remastered 的[授權範圍](../0UsefulExamples/ex_qilin_remastered_/LICENSE_SCOPE.md)與[聲明](../0UsefulExamples/ex_qilin_remastered_/NOTICE)。上游 MIT 條款只適用於涵蓋的素材，請勿套用到無關卡匣。

## 記錄決定

1. 從[授權範圍範本](../templates/game/LICENSE_SCOPE.md#zh-tw)開始，每個元件各列一行，包含內嵌區段。固定來源網址、版本或提交，記錄修改及許可證明所在位置。
2. 視需要[準備聲明](../templates/game/NOTICE)，附上必要的授權全文並保留原始聲明。確認單獨下載卡匣時也能取得必要文件。
3. 若所有權、相容性或散布權不明，請保留在私人環境、換成已確認可用的素材，或取得書面條款。署名無法補足許可。私人往來請勿提交到 Git。
4. 從玩家 README 連到授權範圍。在 [PR](GAME_CONTRIBUTION_GUIDE.md#zh-tw) 摘要說明主要 AI 用途、人工審查及 NOTICE 變動。公開 fork、通過檢查或開 PR 都不會補足缺少的權利。
