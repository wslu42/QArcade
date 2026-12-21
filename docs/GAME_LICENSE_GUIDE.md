# Game licensing and source records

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
