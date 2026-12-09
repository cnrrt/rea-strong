# Agent notes for REA-Strong

REA-Strong applies REA (Reverse Engineer Anything) to the Strong workout app: agents observe how Strong behaves, then build an open-source iPhone app with the same functions for the owner's own use. It is not affiliated with Strong Fitness PTE. LTD. No Mac is available: agents work on mrid6 (Fedora Linux), and the app compiles only on GitHub's macOS runners.

## Start here
1. Read `docs/STATUS.md`: milestones and what waits on the owner.
2. Find your role below and read the core files it lists. `docs/core/01-terms.md` defines every term these files use.
3. The queue is GitHub Issues on `cnrrt/rea-strong`. An issue's labels are its state (`docs/core/02-data-model.md`).

You are ready when you can name your role, your issue (if you have one) and its Done when.

## Roles
| Role | Started by | Ends when | Reads |
|---|---|---|---|
| Lead | a dispatch run (11:00 and 20:00 JST) or the owner | the dispatch run's Done when holds (core 3) | core 1 to 7 |
| Worker | a lead | its PR has green `linux` and `ios` checks, or it reports why not | core 4, 5, 7 and its issue |
| Review | a lead | its verdict is a comment on the PR | core 5, 7, the PR and its issue |
| REA analyst | a lead or the owner | its findings PR is open | core 4 (REA), core 6 |
| @claude | the owner, by mentioning @claude in an issue | its PR is open | this file, core 4, 5, 7 |

## Threads are disposable
A new thread continues from the repo and the issues alone, so nothing lives only in chat. Before a thread ends, every decision, open question and to-do it produced is in a file or an issue (`docs/core/05-docs.md` says which). When the owner says "收尾" (wrap up): write them there, commit or open the PR, then tell the owner the thread is safe to settle.

## Rules for every thread
- Code and docs reach `main` only through a PR from the change's own worktree branch (`docs/core/07-code-flow.md`).
- Strong's code, icons, images and text stay out of this repo. REA raw material stays in `~/rea-work/strong/` (`docs/core/04-architecture.md`).
- Secrets and sign-ins stay in GitHub Actions secrets or in each tool's own store on mrid6 (`docs/core/06-machine.md`).
- The owner decides publishing, payments, Apple and Google accounts, product rules, and changes to `docs/core/`. Ask with an issue labelled `needs-owner`, then continue with work that does not depend on the answer.
- Where a skill in `.claude/skills/` conflicts with `AGENTS.md`, `docs/core/` or `project.yml`, the repo's files win. In a review, a skill's findings outside the issue's Done when and the core files are notes and leave the verdict as it is. PR #22's body lists the conflicts known so far.
- Files agents read are English and follow the `unslop` skill. Replies to the owner are Chinese. The machine clock is JST.
