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

## Game terminology

Read [shared terminology](docs/terminology/README.md) before designing games.
Review canonical changes through documentation PRs. Keep series terms local,
preserve stable identifiers and distinguish player copy from engine events.

## PICO-8 capacity

For new games, major features, engine profile changes or a tight fit, a
one-line estimate of current tokens, change and remaining space is enough.
Skip estimates for small edits. Below 7,200 develop normally. At 7,200–7,800
watch headroom. Above 7,800 suggest ways to save space. These thresholds
require no extra approval or CI gate.

For new Qilin games using only X, H, CX and measurement, prefer Lite.
Keep existing games on their current profile unless a migration is intended.
Use Full for other gates or uncertain dependencies. See the
[profile guide](0UsefulExamples/qilin-game-framework/docs/MICROQISKIT_PROFILES.md#english).

Keep tests and debug code out of production by default. Before release,
measure the final cartridge's tokens, characters and compressed size in
PICO-8. Resolve any hard-limit overflow before shipping (8,192 tokens max).

## Maintain bilingual creator documents

Keep one Markdown file per topic. For the root README, five creator guides,
game Markdown templates and Qilin Remastered player guide, put the entire
English text first and Taiwan Traditional Chinese second. Use named anchors
english and zh-tw with both language links near each title. Do not interleave
translations or hide sections in details blocks. Keep AGENTS.md in English.

Update both halves together. Repeat exact code fences in context. Keep paths
and commands intact. Link Chinese readers to #zh-tw in other bilingual files.
Use data-doc for portal links to bilingual Markdown. Leave source links,
legal originals and third-party notices intact. Translate only instructions
in plain-text NOTICE templates. Review meaning and rendered layout, stage
changes and run python .github/scripts/check_languages.py plus hygiene tests.
