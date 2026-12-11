# Core 2: data model

The queue lives on GitHub: issues, their labels and comments, and the PRs that close them. `main` takes changes only through PRs, so state that changes several times a day stays out of files. Terms are in core 1 (`docs/core/01-terms.md`).

## Issue
| Part | Holds |
|---|---|
| Title | the outcome, in a few words |
| Body | **Why**, **Done when** (a checklist), **Notes** (blockers, the issue numbers it waits on) |
| State label | exactly one of the states below while the issue is open |
| Priority label | `p1`, `p2` or `p3`. Order only: p1 runs first, then the oldest |
| Other labels | `emulator` when the work needs the Android emulator; `claude` when @claude owns it |
| Comments | one per attempt: thread link, branch, start time (JST); then its result |

The owner may write a short issue from the phone. The next lead completes its Why and Done when before launching anything.

## States
| From | To | When | Also |
|---|---|---|---|
| new | `todo` | Why and Done when are filled | priority label set |
| `todo` | `running` | a lead launches a worker or an REA analyst | attempt comment; the thread takes a slot |
| `running` | `review` | the worker's PR has green `linux` and `ios` checks | the PR body says `Closes #<n>` |
| `running` | `todo` | the worker fails, or stops after 5 red CI rounds | reason in the attempt comment; the lead closes the PR, so the next attempt starts from `main` (core 7) |
| `review` | closed | the PR merges | worktree and branch removed (core 7) |
| `review` | `todo` | the review rejects | the rejection comment lists what to fix; the PR stays open, and the next attempt continues it |
| any open | `blocked` | it waits on another issue or a decision | Notes names the issue it waits on |
| `blocked` | `todo` | the issue it waited on closes | |
| any open | closed, not planned | the lead or the owner drops it | reason in a comment |

After the third failed attempt, the lead stops launching workers on the issue, labels it `blocked`, and opens a `needs-owner` issue that quotes the three reasons.

## Decision (`needs-owner` issue)
| Part | Holds |
|---|---|
| Question | one sentence the owner can answer from the phone |
| Options | lettered, each with what it changes |
| Recommendation | one option and the reason |
| Blocks | the issue numbers waiting on it |

When the owner answers in a comment, the lead writes the rule into the matching file (`docs/decisions.md`, a core file, or the product docs) in a PR whose body says `Closes #<decision>`.

Some `needs-owner` issues are actions only the owner can do, such as signing in to an account. They use the same labels and close when the owner reports the step done.

## Dispatch log
One pinned issue titled "Dispatch log". Each dispatch run adds one comment: time (JST), issues started, reviewed, merged or ready to merge, failed, waiting on the owner, the days since the last phone install, and the run's T3 thread link.

## STATUS
`docs/STATUS.md` holds milestone state and what the owner must do next. It changes through a PR when a milestone moves, not on every dispatch run.

## Limits
- Slots: 2 running worker, review or REA analyst threads, 1 while the emulator runs.
- CI: 5 red rounds per attempt. An `ios` job that ends `cancelled` because no runner took it counts neither as a red round nor as a failed attempt (core 7).
- Attempts: 3 per issue before the owner hears about it.
