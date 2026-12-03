# Core 5: docs

Which file holds what, so a thread knows where its results go before it ends. Terms are in core 1, `docs/core/01-terms.md`.

## Files
| File | Holds | Changes when |
|---|---|---|
| `AGENTS.md` | roles, the start-here steps, and the rules for every thread | the owner approves a rule change |
| `docs/core/01` to `07` | how agents work on this repo | the owner approves a rule change |
| `docs/product/01-terms.md`, `02-data-model.md`, `03-data-flow.md` | the app's terms, data model and data flow, written in M1 one layer per discussion | the owner approves a change to that layer |
| `docs/STATUS.md` | milestone state and what waits on the owner | a milestone moves |
| `docs/decisions.md` | why each component, tool and rule is here, with the date of the decision | a PR adds, drops or swaps one |
| `docs/research/<YYYY-MM-DD>-<topic>.md` | one investigation of tools or libraries. Each line says verified, reported, inferred or proposed, and names its source | once, when written |
| `docs/research/strong/<topic>.md` | phase a findings about Strong (core 4) | an REA analyst observes more |
| `docs/runs/<YYYY-MM-DD>-<issue>.md` | one run worth keeping, such as the first phone install or a measured number: commands, output, start and end times, the commit | once, when written |
| `README.md` | what the app is, the disclaimer, how to build and install it, the docs list, the license | the build or install steps change |
| `CLAUDE.md` | the single line `@AGENTS.md` | never |

## Where a thread's results go
| Result | Goes to |
|---|---|
| a decision the owner made | `docs/decisions.md`, or the core or product file it changes, in a PR |
| a question for the owner | a `needs-owner` issue (core 2) |
| work still to do | a new issue with Why and Done when |
| progress or the result of the current issue | a comment on that issue |
| a fact learned about a tool | a research note, or a new line in the note it belongs to |
| a milestone that moved | `docs/STATUS.md`, in a PR |

## Writing
- Every file is English and follows the `unslop` skill. Replies to the owner are Chinese.
- Write a cause, number or claim only when a file, a command's output or a CI log supports it, and name that source. Otherwise write "cause not known".
- Times are JST, and no time is later than the commit that writes it.
- These files hold current rules and state. Past attempts and how a decision was reached live in closed issues and git history.
- Product docs describe this app's behavior in this repo's own terms. What may come from Strong is in core 4.
