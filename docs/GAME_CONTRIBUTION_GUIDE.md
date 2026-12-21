<a name="english"></a>

# Contribute a game to QArcade

[English](#english) · [台灣正體中文](#zh-tw)

You can keep a [prototype](CREATE_YOUR_FIRST_GAME.md) local. To propose a
game, first discuss the pitch, destination, owners, terms and maintenance
plan with a maintainer. Share only cleared material. Get written agreement
on content and any new code scope before submitting. Existing code intake
is limited to expressly covered paths. See [CONTRIBUTING](../CONTRIBUTING.md)
and the [license checklist](GAME_LICENSE_GUIDE.md).

## Establish the base

Follow the [Git workflow](GIT_WORKFLOW.md) for checkout inspection and
publication. Replace USER and signal-garden throughout. Confirm the branch
name is free. Preserve existing work and record the base SHA.

**External creator** — fork wslu42/QArcade on GitHub, then run in a fresh
directory. Here origin is your fork and upstream is canonical.

```sh
git clone https://github.com/USER/QArcade.git
cd QArcade
git remote add upstream https://github.com/wslu42/QArcade.git
git remote -v
git fetch origin
git fetch upstream
git status -sb
git rev-parse upstream/main
git switch --no-track -c agent/signal-garden upstream/main
```

**Collaborator with write access** — in a clean canonical clone verify
origin is wslu42/QArcade, fetch origin and branch with
`git switch --no-track -c agent/signal-garden origin/main`.
Use origin/main for all comparisons below in this case.

## Prepare a focused submission

- Agree on a path such as `0UsefulExamples/ex_signal_garden_/`. Include a
  headerless `ex_signal_garden.p8`, a player README and a license scope.
  Include notices when applicable. Start from the [templates](../templates/game/).
  Fill every field or remove it. Keep the design brief local unless agreed.
- Separate shared framework changes into their own review. Keep exports,
  local previews and caches out of Git. Preserve tracked reference assets.
- Play the native build. Record controls, success, failure, restart and
  sampled behavior. Inspect previews for overlap. Run the framework tests
  from [setup](GETTING_STARTED.md). Document any unavailable checks.
- Stage only reviewed files. Add NOTICE separately if required.

```sh
git add -- 0UsefulExamples/ex_signal_garden_/ex_signal_garden.p8 0UsefulExamples/ex_signal_garden_/README.md 0UsefulExamples/ex_signal_garden_/LICENSE_SCOPE.md
git diff --cached --stat
git diff --cached
git diff --cached --check
python .github/scripts/check_hygiene.py
python -m unittest discover -s .github/scripts -p "test_*.py"
```

Review the index for secrets, unrelated edits and missing credits. Fix
failures, restage and rerun. For the fork route, continue with the following.

```sh
git commit -m "feat: add Signal Garden"
git fetch upstream
git log --oneline upstream/main..HEAD
git diff --check upstream/main...HEAD
git diff upstream/main...HEAD
git status -sb
```

## Publish and review

If main advanced, check integration and retest affected changes. Verify the
push destination and current branch again. With publication approval run
`git push -u origin HEAD:refs/heads/agent/signal-garden`. Compare
`git rev-parse HEAD` with `git ls-remote origin refs/heads/agent/signal-garden`.

Check for an existing PR. With PR approval open one from the verified head
to **wslu42/QArcade main** using the [PR template](../.github/pull_request_template.md).
Include test evidence, known gaps, provenance, AI assistance and human review.
Respond to feedback on the same branch. Recheck CI after every update.

The required **hygiene** check covers repository conventions. Reviewers
still assess gameplay, test evidence and rights. A skipped framework run
gives no runtime evidence. Only an authorized maintainer should merge after
review and passing required checks. Use squash merge by default, verify
main CI and [sync safely](GIT_WORKFLOW.md). Fork users can fast-forward a
clean local main from freshly fetched upstream/main. Stop on divergence.
Release and branch cleanup are separate decisions.

---

<a name="zh-tw"></a>

# 向 QArcade 貢獻遊戲

[English](#english) · [台灣正體中文](#zh-tw)

[原型](CREATE_YOUR_FIRST_GAME.md#zh-tw)可以只留在本機。若要提案，先和維護者討論構想、存放位置、權利人、條款及維護計畫。只分享已確認可用的內容。提交前就內容與新增程式的授權範圍取得書面共識。目前只接受明確納入授權範圍的路徑所涵蓋的程式貢獻。請參閱[貢獻規範](../CONTRIBUTING.md)與[授權清單](GAME_LICENSE_GUIDE.md#zh-tw)。

## 確認基底

依 [Git 工作流程](GIT_WORKFLOW.md)檢查工作目錄與發布設定。將所有 USER 和 signal-garden 換成自己的名稱。確認分支名稱未被使用，保留既有工作並記錄基底提交的 SHA。

**外部創作者**請先在 GitHub 建立 wslu42/QArcade 的 fork，再從新目錄執行下方指令。origin 指向個人 fork，upstream 指向官方儲存庫。

```sh
git clone https://github.com/USER/QArcade.git
cd QArcade
git remote add upstream https://github.com/wslu42/QArcade.git
git remote -v
git fetch origin
git fetch upstream
git status -sb
git rev-parse upstream/main
git switch --no-track -c agent/signal-garden upstream/main
```

**有寫入權限的協作者**請在乾淨的官方副本確認 origin 是 wslu42/QArcade，執行 `git fetch origin`，再用 `git switch --no-track -c agent/signal-garden origin/main` 建立分支。後續抓取和比較都改用 origin 與 origin/main。

## 準備範圍明確的貢獻

- 議定存放路徑，例如 `0UsefulExamples/ex_signal_garden_/`。納入沒有卡匣標頭的 `ex_signal_garden.p8`、玩家 README、授權範圍與必要聲明。[使用範本](../templates/game/)時請填妥或移除每個欄位。未另行議定時，設計簡報留在本機。
- 共用框架變更另案審查。匯出檔、本機預覽與快取不加入 Git。保留已追蹤的參考素材。
- 試玩原生版本，記錄操作、成功、失敗、重玩及取樣結果。檢查預覽有無重疊。依[入門指南](GETTING_STARTED.md#zh-tw)執行框架測試，註明未能執行的檢查。
- 只暫存已檢查的檔案。需要 NOTICE 時另行加入。

```sh
git add -- 0UsefulExamples/ex_signal_garden_/ex_signal_garden.p8 0UsefulExamples/ex_signal_garden_/README.md 0UsefulExamples/ex_signal_garden_/LICENSE_SCOPE.md
git diff --cached --stat
git diff --cached
git diff --cached --check
python .github/scripts/check_hygiene.py
python -m unittest discover -s .github/scripts -p "test_*.py"
```

執行第一組指令檢查暫存內容，確認無機密、無關變更或遺漏署名。若失敗，修復後重新暫存並重測。使用 fork 者再執行第二組指令。

```sh
git commit -m "feat: add Signal Garden"
git fetch upstream
git log --oneline upstream/main..HEAD
git diff --check upstream/main...HEAD
git diff upstream/main...HEAD
git status -sb
```

## 發布與審查

若 main 已更新，檢查整合結果並重測受影響項目。再次核對推送目的地與目前分支。取得發布授權後，執行 `git push -u origin HEAD:refs/heads/agent/signal-garden`，再比對 `git rev-parse HEAD` 與 `git ls-remote origin refs/heads/agent/signal-garden` 的 SHA。

先查是否已有 PR。獲准後從核對過的分支向 **wslu42/QArcade main** 開 PR，[依範本](../.github/pull_request_template.md)附上測試證據、已知缺口、來源、AI 協助與人工審查情形。在同一分支回應意見，每次更新後重查 CI。

必要的 **hygiene** 檢查涵蓋儲存庫慣例。審查者仍須評估玩法、測試證據與權利。略過的框架測試無法證明遊戲可執行。只有獲授權的維護者應在審查完成且必要檢查通過後合併。預設採壓縮合併（squash merge），再確認 main 的 CI 並[安全同步](GIT_WORKFLOW.md)。使用 fork 者可從最新 upstream/main 快轉乾淨的本機 main。若歷史分歧就停止。發行與清理分支分別決定。
