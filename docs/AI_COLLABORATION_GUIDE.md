# Creating a game with an AI assistant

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
