# Status

Updated: 2026-12-03 15:57 JST

## Milestones
| Id | Milestone | State |
|---|---|---|
| M0 | Workflow: the agent docs, the `linux` and `ios` checks, an unsigned IPA from `main`, the issue queue and dispatch runs | PR #1. `scripts/ci.sh` passed on mrid6, and PR #1's run is the first `ios` build. Branch protection and the dispatch schedule follow in #3. |
| M1 | Product docs in `docs/product/`: terms, then data model, then data flow, one discussion with the owner per layer | #11, #12 and #13, after REA phase a |
| M2 | The app on the owner's iPhone through `scripts/phone-install.sh` | waits on M0, the setup wizard (#4) and the owner's run of it (#5) |
| M3 | The first version, with the v1 scope in `docs/decisions.md` | waits on M1 |
| REA a | Findings on Strong's v1 flows in `docs/research/strong/` | #10, after the emulator and REA setup (#8) and Strong's install (#9) |

## Open bugs
None.

## Waiting on the owner
- Merge PR #1 once both checks pass.
- The `needs-owner` issues: `gh issue list --repo cnrrt/rea-strong --label needs-owner`. Now #5, then #9.
