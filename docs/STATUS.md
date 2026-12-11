# Status

Updated: 2026-12-04 20:12 JST

## Milestones
| Id | Milestone | State |
|---|---|---|
| M0 | Workflow: the agent docs, the `linux` and `ios` checks, an unsigned IPA from `main`, the issue queue and dispatch runs | Done on 2026-12-03. PR #1 merged as 8644952, and main's first `ci` run (47079246848) passed and uploaded the unsigned IPA. Branch protection and two daily dispatch runs are set (#3), and the first dispatch run started at 20:00 JST. Scheduled runs start in a fresh session of the thread "REA-Strong dispatch" in the main checkout (#15), and #19 asks whether each run should start a new thread instead. |
| M1 | Product docs in `docs/product/`: terms, then data model, then data flow, one discussion with the owner per layer | #11, #12 and #13, after REA phase a |
| M2 | The app on the owner's iPhone through `scripts/phone-install.sh` | waits on the setup wizard (#4) and the owner's run of it (#5) |
| M3 | The first version, with the v1 scope in `docs/decisions.md` | waits on M1 |
| REA a | Findings on Strong's v1 flows in `docs/research/strong/` | #10, after the emulator and REA setup (#8), Strong's install (#9) and #15 |

## Open bugs
None.

## Waiting on the owner
- Merge each PR that a dispatch run reports as approved with green checks. The owner merges until M1 is done.
- The `needs-owner` issues: `gh issue list --repo cnrrt/rea-strong --label needs-owner`. Now #19. #5 follows once PR #17 (#4) merges, and #9 once #8 is done.

<!-- Test change for PR #50. Never merged. -->
