# Contribute a game to QArcade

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
