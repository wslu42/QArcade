# Git workflow for QArcade

Use this workflow for human and agent changes. The canonical remote is
wslu42/QArcade on GitHub. Examples use the task name agent/short-task.
Replace it with the actual branch name.

## 1. Inspect and choose the base

```sh
git rev-parse --show-toplevel
git remote get-url origin
git remote get-url --push origin
git status --short --branch
git diff --stat
git diff --cached --stat
git branch -vv
git worktree list
git fetch origin
git rev-parse origin/main
git branch --all --list '*agent/short-task'
```

Check fetch and push destinations without sharing embedded credentials. For
forks, explicitly establish the publishing remote and upstream base first.
If fetch fails, do not call cached refs current. If the name already exists,
inspect the branch and its owner before resuming. Do not reset it.

For a fresh task in a clean tree run
`git switch --no-track -c agent/short-task origin/main`. The branch should
track its own remote after publication. If the checkout contains other work,
use an isolated worktree or clone with a verified base and separate path.
Leave the original checkout in place. For approved exceptions record the
actual base in the PR, especially if a parent feature is still unmerged.

## 2. Validate the staged change

Review new files, untracked files and deletions. Use `git add -- path/to/file`
or `git add -p -- path/to/file` for a shared file. Avoid blanket staging.
From the repository root run the following after staging.

```sh
git diff --cached --stat
git diff --cached
git diff --cached --check
python .github/scripts/check_hygiene.py
python -m unittest discover -s .github/scripts -p "test_*.py"
```

The checker reads the Git index. It checks tracked cartridge sources and
derived example READMEs, and rejects common accidental local artifacts.
It does not scan for every secret or establish ownership. Inspect the diff
for credentials, large binaries, unexpected line-ending churn and notices.
If a credential leaks, stop publication and alert the owner without quoting it.

For framework or derived game changes, run the existing framework tests in
`0UsefulExamples/qilin-game-framework` using
`python -m unittest discover -s tests -v` in a prepared environment. Follow
the preview workflow for visual changes. Report which native PICO-8 checks
ran and any limitations. Keep native exports outside the tracked source.
The upstream reference mirror at
`0UsefulExamples/qilin-game-framework/reference/qilin.p8` is refreshed
verbatim by the existing bot and may have an envelope. Do not apply that
exception to derived sources or manually normalize the mirror.

Use a focused commit such as `git commit -m "fix: preserve the selected qubit"`.
Verify the resulting commit and remaining local work.

## 3. Review, publish and open a PR

```sh
git fetch origin
git status --short --branch
git log --oneline origin/main..HEAD
git diff --stat origin/main...HEAD
git diff --check origin/main...HEAD
git diff origin/main...HEAD
```

Review the entire proposed PR, including inherited commits. If main advanced,
check for conflicts and rerun affected tests on the integration result.
Rebase only private, unshared commits when appropriate. On a published branch
prefer merging origin/main if an update is required. Resolve only understood
conflicts. On rejection fetch and inspect divergence. Never retry with force.

| User request | Authorized action |
| --- | --- |
| Push | Publish the named feature branch and verify the remote SHA |
| Create PR | Open a PR from the published branch into main |
| Merge to main | Integrate the approved PR after checks and required review |
| Publish a release | Follow the separately agreed release scope and destination |

Requests can be combined. If the user asks to push to main, use the PR route
by default. Explain any missing authorization for publishing or merging.
An exceptional direct update requires an explicit direct-push instruction,
maintainer permission and branch rules that allow it. Never bypass protections.
The reference-sync bot's write permission is not a precedent for agent pushes.

After push authorization, verify the current branch and use an explicit refspec.

```sh
git branch --show-current
git push --set-upstream origin HEAD:refs/heads/agent/short-task
git rev-parse HEAD
git ls-remote origin refs/heads/agent/short-task
```

The two SHAs must match. With PR authorization check for an existing PR
before opening one. Use the GitHub connector or GitHub UI, set base main,
verify the head repository and branch, and fill in the PR template.
Check the actual CI results. Pending, skipped and missing checks are distinct
from passing checks. The read-only hygiene workflow covers all PR paths to main.
The existing framework workflow has narrower path filters and may write a
reference refresh after a main push. Only GitHub settings can require checks
and approvals. This document does not configure branch protection.

## 4. Merge and reconcile

With explicit merge approval verify the PR head SHA is still the reviewed one,
the base is main, required checks and reviews pass, and no conflicts remain.
Use GitHub squash merge by default where enabled. Recheck after new commits.
Verify the merged PR and resulting commit on origin/main before cleanup.

```sh
git fetch origin
git branch -vv
git worktree list
git status --short --branch
```

In a clean checkout where main is available, run `git switch main` and
`git merge --ff-only origin/main`. If local main diverged or is checked out
elsewhere, preserve it and report the situation. Never reset it to match.
Clean up only the completed task's branch or worktree when authorized and
after checking for newer work. Squash merges may make safe deletion with
`git branch -d` refuse. Leave the branch intact instead of forcing deletion.
Report the merge commit, synchronization outcome and remaining work.
