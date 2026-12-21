# QArcade agent instructions

Apply this file across the checkout. Read [Git workflow](docs/GIT_WORKFLOW.md)
and [Contributing](CONTRIBUTING.md) before editing. Check nested AGENTS.md
files and the nearest LICENSE_SCOPE.md. For Qilin derivatives also read
[the framework instructions](0UsefulExamples/qilin-game-framework/AGENTS.md)
and the relevant layout, input and preview contracts.

## Start safely

- Verify the repository root, origin owner and name, branch, upstream, worktrees,
  staged, unstaged and untracked files. Record the starting commit.
- Fetch origin before choosing a base. By default branch from the fetched
  origin/main using agent/<short-kebab-task>. Do not assume local main is current.
  For a user-specified base or an existing task, verify and reuse that base.
- Preserve unrelated changes. Never discard, stash, move or stage someone
  else's work to get a clean tree. Use an isolated checkout when needed.
  Do not change global Git settings to bypass an ownership check.

## Deliver a focused change

- Keep changes within scope. Stage named paths or reviewed hunks. Inspect the
  staged diff and run the checks in the workflow before committing.
- Keep local exports, credentials and caches out of commits. Preserve canonical
  tracked previews, original notices and game-specific content boundaries.
- Use a short imperative commit subject. Separate unrelated fixes.
- Local inspection, testing and task commits are fine. Publish only the actions
  authorized by the user. A push covers the task branch only. A PR targets main.
  Merging needs explicit approval, even if the PR is green. Never push straight
  to main as part of a normal delivery. Never force-push main.
- Do not rewrite shared history, hard-reset, clean the checkout, bypass checks,
  or delete unrelated branches. Stop on an unexpected remote, divergence or a
  conflict that could overwrite user work. Report the specific risk.
- Report branch, commit, changed paths, validation and gaps, remote status,
  PR URL and merge status. Verify remote results before claiming success.

## Maintain bilingual creator documents

Keep the root README onboarding section, the five creator guides linked there
and templates/game in English followed by Taiwan Traditional Chinese.
For each Markdown section use an open details block with a summary labelled
台灣正體中文. Update both languages together. Share code blocks, commands
and images. Keep identifiers, paths and URLs unchanged. In plain-text
NOTICE templates translate only the instructions. Preserve legal originals
and third-party notices verbatim. Check links, rendering and meaning in both
languages before publication.

<details open>
<summary>台灣正體中文</summary>

### 維護雙語創作者文件

根目錄 README 的入門區、其中連結的五份創作者指南與 templates/game 均採英文在前、台灣正體中文在後。
每節 Markdown 使用預設展開的 details 區塊，摘要標為「台灣正體中文」。兩種語言同步更新，
共用程式碼區塊、指令與圖片。識別名稱、路徑與網址保持原樣。純文字 NOTICE 範本只翻譯填寫指引。
法律文件與第三方聲明逐字保留原文。發布前檢查連結、顯示效果及雙語語意。

</details>
