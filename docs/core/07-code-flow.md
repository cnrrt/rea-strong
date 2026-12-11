# Core 7: code flow

How a change reaches `main`. Who launches workers and reviews is in core 3, `docs/core/03-data-flow.md`; what the checks run is in core 4, `docs/core/04-architecture.md`.

## Worktrees
- One issue, one branch, one worktree, one PR. Two threads never edit the same checkout.
- The main checkout stays on `main` with a clean tree, at `origin/main` after `git pull --ff-only`. The lead, reviews and REA analysts work in it and leave its files and branch as they found them.
- A worker's branch is `<issue>-<slug>`, for example `12-rest-timer`. `delegate_task` makes the worktree, and the worker renames its branch with `git branch -m <issue>-<slug>`.
- An REA analyst makes its own worktree for the findings PR: `git fetch origin && git worktree add ../rea-strong-wt/<branch> -b <branch> origin/main`.

## A new attempt
- When the issue has an open PR, the review rejected it (core 2). The worker continues that PR: `git fetch origin <branch> && git switch -C <branch> origin/<branch>` in its worktree, then it fixes each point of the rejection comment and pushes.
- Otherwise the worker starts from `main`.

## The hook
`scripts/hooks/pre-commit` refuses commits on `main`. Enable it once per clone with `git config core.hooksPath scripts/hooks`; worktrees share the setting. On GitHub, branch protection on `main` requires a PR and both checks.

## Before pushing
- Run `scripts/ci.sh` in the worktree until it prints `[ci] ok`. A step that prints SKIPPED runs only in CI.
- Code under `App/` and `AppUITests/` compiles only in the `ios` job, so push and read its result.

## PR
- Open it with `gh pr create` and fill every section of `.github/pull_request_template.md`. Why starts with `Closes #<issue>`. Done when copies the issue's list. How it was checked gives each command with its output, and for a UI change, each screenshot by name with what it shows.
- Docs that the change makes stale are updated in the same PR.

## Checks
- The `linux` and `ios` jobs run on each push to the PR. When they finish, `scripts/ci-fetch.sh` downloads the logs and screenshots into `.ci/remote/<run id>/`. It exits 0 when the run passed, 1 when it failed, and 3 when it has not finished.
- A red run starts a round: read `failed.log`, fix, run `scripts/ci.sh`, push. After the fifth red round of an attempt, stop and report what failed.
- An `ios` job that ends `cancelled` with the annotation "The job was not acquired by Runner of type hosted even after multiple attempts" got no runner within 15 minutes (`docs/research/2026-12-11-github-macos-runner-queue.md`). `gh api repos/cnrrt/rea-strong/check-runs/<job id>/annotations` shows the annotation. It is neither a red round nor a failed attempt. Re-run the job with `gh run rerun <run id> --failed`, up to 3 times. If it still gets no runner, report the run id and end, and the next dispatch run re-runs it.

## Merge
- A PR merges by squash once both checks pass and a review comment starting with "Approved" names its head commit.
- Until M1 is done, the owner merges. After M1, the lead merges with `gh pr merge <pr> --squash --delete-branch`, after the cleanup below.

## Cleanup
The lead cleans up each finished attempt from the main checkout. Removing an attempt's worktree and local branch is `git worktree remove --force <path>`, then `git branch -D <branch>`; `git worktree prune` clears entries whose directory is already gone.

| Attempt | Cleanup |
|---|---|
| merged | remove the worktree and local branch, then `git pull --ff-only` |
| rejected | remove the worktree and local branch. The PR and its remote branch stay for the next attempt |
| failed | `gh pr close <pr> --delete-branch` when it has a PR, then remove the worktree and local branch |

## Git limits
- Commits and pushes go to the issue's branch. `main` changes only through a merged PR.
- Rewrite history only on your own branch, before its review starts.
- Secrets (core 6) and Strong material (core 4) never enter a commit.

## Rule changes
A change to `AGENTS.md` or `docs/core/` starts as a `needs-owner` issue, and the PR that writes the owner's answer says `Closes #<decision>`. Running work finishes under the old rule; the next attempt follows the new one.

## Source
One worktree per change and throwing away a failed branch come from the owner's interview-preparation project (`guide/core/07-code-flow.md`), which follows Theo's "You're using AI agents wrong" (https://sozai.app/transcript/using-ai-agents-wrong/). GitHub's squash merge replaces that project's `merge.sh`, because the `ios` check runs only on GitHub.
