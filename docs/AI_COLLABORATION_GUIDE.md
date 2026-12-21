<a name="english"></a>

# Creating a game with an AI assistant

[English](#english) · [台灣正體中文](#zh-tw)

Start with [a working local cartridge](GETTING_STARTED.md). Fill in the
[design brief](../templates/game/GAME_DESIGN_BRIEF.md) in your own words.
Decide which files you can share with your chosen tool. Keep credentials,
private art and unpublished work outside its context unless cleared.

## First prompt

Paste this into your coding assistant with your brief. Replace the example
goal and branch name. For a fork, name the canonical upstream explicitly.

> I want to build a solo game where a measured address lights a garden.
> Read AGENTS.md, docs/GIT_WORKFLOW.md, CONTRIBUTING.md, the nearest license
> scopes and the Qilin framework instructions. Inspect the checkout, remotes
> and existing work. Report the base commit, suggested framework variant,
> reserved controls, file paths, asset sources and three playable tests.
> Plan only. Flag unknown rights and ask about unresolved gameplay decisions.

## Work in small steps

1. **Choose a rule.** Decide what happens on a failed or unstable run.
   For example, Photon Runner keeps a previous route. An instant attack
   could fizzle instead. Ask the agent to explain the difference using a
   single turn. Approve the behavior before asking for code.
2. **Build locally.** Try “From the verified canonical main create
   agent/signal-garden. Implement only the [two-level exercise](CREATE_YOUR_FIRST_GAME.md)
   in its own folder. Preserve the shared controller and simulator. Use
   local exports only. Stop before publication.” For a private experiment
   you can stop here.
3. **Review by playing.** Ask for a guided preview, a native test log and
   the changed file list. Try an empty circuit, X and H. Hold a button
   across a transition. Check the actual score, animation and restart.
   Report expected and observed behavior, the input sequence and build.
   Request one fix at a time.
4. **Audit the result.** Ask for a diff against the base, test commands,
   skipped checks and a source inventory including generated assets.
   Personally inspect code, text, sprites and audio. Record the tool,
   significant assistance, changes and human review status. Resolve
   [rights questions](GAME_LICENSE_GUIDE.md) before any public push.

## Control publication

A creator decides what to share. A maintainer decides what the project
accepts. After scope agreement and review you might say “Push only
agent/signal-garden to my verified fork and open a PR against
wslu42/QArcade main. Report the remote commit and actual CI results.
Do not merge.” See the [contribution steps](GAME_CONTRIBUTION_GUIDE.md).

A request to push alone does not authorize a PR. Merge and release each
need their own approval. If a remote is unexpected, a test is inconclusive
or a contributor's permission is missing, ask for the evidence and keep
the affected work local.

---

<a name="zh-tw"></a>

# 與 AI 助理一起創作遊戲

[English](#english) · [台灣正體中文](#zh-tw)

先讓[本機卡匣](GETTING_STARTED.md#zh-tw)跑起來，用自己的話填寫[設計簡報](../templates/game/GAME_DESIGN_BRIEF.md#zh-tw)。確認哪些檔案可以交給選用的工具。除非已獲許可，請勿提供憑證、私人美術或尚未公開的作品。

## 起始提示詞

將以下內容連同簡報交給程式助理，換成自己的目標與分支名稱。若使用 fork，請明確指出官方上游儲存庫。

> 我想做一款單人遊戲，讓量測得到的位址點亮花園。請先閱讀 AGENTS.md、docs/GIT_WORKFLOW.md、CONTRIBUTING.md、最接近各檔案的授權範圍說明及 Qilin 框架指引。檢查工作目錄、遠端與既有變更。回報基底提交、建議框架版本、保留按鍵、檔案路徑、素材來源與三項試玩測試。只做規劃。標出權利不明處，並詢問尚未決定的玩法。

## 分階段協作

1. **決定規則。** 定義執行失敗或結果不穩定時的行為。Photon Runner 保留原路線，即時攻擊則可以直接失效。請助理用一回合說明差異，確認行為後才要求寫程式。
2. **本機製作。** 可以說「從已核對的官方 main 建立 agent/signal-garden。在獨立目錄只實作[雙關卡練習](CREATE_YOUR_FIRST_GAME.md#zh-tw)，保留共用控制器與模擬器。只在本機匯出，不公開。」私人練習可到此為止。
3. **實際試玩。** 要求附引導標記的預覽、原生測試紀錄與變更清單。試空電路、X、H，跨畫面按住按鍵。檢查分數、動畫與重新開始。回報版本、輸入順序、預期和實際行為，每次修正一件事。
4. **檢查成果。** 索取相對基底的差異、測試指令、略過項目和包含生成素材的來源清單。親自檢查程式、文字、精靈圖與音訊。記錄工具、主要協助、修改與人工審查狀態。公開推送前先[釐清授權](GAME_LICENSE_GUIDE.md#zh-tw)。

## 控制發布權限

創作者決定分享哪些內容，維護者決定專案接納哪些內容。議定範圍並完成檢查後，可以說「只將 agent/signal-garden 推送到已核對的個人 fork，向 wslu42/QArcade 的 main 開 PR。回報遠端提交與實際 CI 結果。不要合併。」操作流程見[貢獻指南](GAME_CONTRIBUTION_GUIDE.md#zh-tw)。

只授權推送不包含開 PR。合併和發行各需另行授權。若遠端不符預期、測試無法下結論或缺少貢獻者許可，請索取證據，相關工作先留在本機。
