# Status

Updated: 2026-12-03 15:50 JST

## Milestones
| Id | Milestone | State |
|---|---|---|
| M0 | Workflow: the agent docs, the `linux` and `ios` checks, an unsigned IPA from `main`, the issue queue and dispatch runs | On branch `setup/workflow`. `scripts/ci.sh` passed on mrid6. The `ios` job has not run yet. Branch protection and the dispatch schedule follow the merge. |
| M1 | Product docs in `docs/product/`: terms, then data model, then data flow, one discussion with the owner per layer | waits on REA phase a |
| M2 | The app on the owner's iPhone through `scripts/phone-install.sh` | waits on M0 and the owner's setup |
| M3 | The first version, with the v1 scope in `docs/decisions.md` | waits on M1 |
| REA a | Findings on Strong's v1 flows in `docs/research/strong/` | waits on the emulator and REA setup |

## Open bugs
None.

## Waiting on the owner
`gh issue list --label needs-owner` lists each item.
