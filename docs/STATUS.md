# Status

Updated: 2026-12-11 11:23 JST

## Milestones
| Id | Milestone | State |
|---|---|---|
| M0 | Workflow: the agent docs, the `linux` and `ios` checks, an unsigned IPA from `main`, the issue queue and dispatch runs | Done on 2026-12-03. PR #1 merged as 8644952, and main's first `ci` run (47079246848) passed and uploaded the unsigned IPA. Branch protection and two daily dispatch runs are set (#3), and the first dispatch run started at 20:00 JST. Scheduled runs start in a fresh session of the thread "REA-Strong dispatch" in the main checkout (#15). The owner chose a new thread per run (#19 b), which waits on the owner's T3 schedule settings and PR #18. |
| M1 | Product docs in `docs/product/`: terms, then data model, then data flow, one discussion with the owner per layer | #11, #12 and #13, in that order. #11, the terms, waits on a discussion with the owner. |
| M2 | The app on the owner's iPhone through `scripts/phone-install.sh` | waits on the owner's run of the setup wizard (#5), which the owner paused on 2026-12-09 |
| M3 | The first version, with the v1 scope in `docs/decisions.md` | waits on M1 |
| REA a | Findings on Strong's v1 flows in `docs/research/strong/` | Done on 2026-12-11. PR #39 merged as 98c874b with the six flows observed in Strong v6.3.1 in the Android emulator (#10). |

## Open bugs
- `scripts/ci-fetch.sh` reports a failed download as a run with no artifacts, so it exits 0 for a passed run (#41, #47).

## Waiting on the owner
- Merge each PR that a dispatch run reports as approved with green checks. The owner merges until M1 is done.
- The `needs-owner` issues: `gh issue list --repo cnrrt/rea-strong --label needs-owner`. Now #11, the M1 terms discussion, and #19, the T3 schedule settings. #5 is paused until the owner resumes it.
