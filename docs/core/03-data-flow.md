# Core 3: data flow

A dispatch run moves the queue forward once. The T3 schedule starts one at 11:00 and one at 20:00 JST, each in a new thread in the main checkout, and the owner can start one by saying "dispatch". Both schedules use "New thread each run" and "Use the project checkout" in T3 Settings > Scheduled tasks. REA is registered for the main checkout only (core 6), so the reviews and REA analysts that a lead launches with shared isolation run there too. The owner settles a run's thread after reading its reply. T3 skips a scheduled run while it is closed. States follow the table in core 2 (`docs/core/02-data-model.md`); launch messages are in `docs/core/03-messages.md`.

## Steps
1. **Read.** Run `git pull --ff-only` in the main checkout, then read `docs/STATUS.md`; open issues and PRs (`gh issue list --state open --json number,title,labels,comments`, `gh pr list --json number,headRefName,statusCheckRollup`); the newest CI run on main (`gh run list --branch main --limit 1`); `free -m`; `adb devices` for a running emulator; `~/.local/state/rea-strong/last-phone-install`.
2. **Settle.** For each `running` or `review` issue, read the last messages of its thread (`t3_thread_read`) and its PR, then apply the matching core 2 transition. Settle each thread whose issue left `running` or `review`. Clean up each finished attempt as core 7 says.
3. **Review.** Launch a review for each open PR whose checks are green, whose head commit has no verdict, and that has no running review thread. That covers PRs from workers, @claude and Dependabot.
4. **Merge.** Until M1 is done, list approved PRs with green checks in the reply; the owner merges them. After M1, merge them yourself as core 7 says.
5. **Fill slots.** Take `todo` issues by priority, then age. Skip issues labelled `blocked`, `needs-owner` or `claude`, and `emulator` issues while the emulator slot is taken. Before each launch, read `free -m`. When its `available` column is under 2048 MB, launch nothing more and give the number in the reply. Under the emulator memory limit (core 6), skip `emulator` issues too and give the number. Launch until the slots are full or no eligible issue is left.
6. **Wait.** Wait with `t3_thread_wait` on the reviews this run started and on workers likely to finish soon. When one finishes, repeat step 2 for its issue and step 5 for the freed slot. Stop when none of this run's reviews is still running, or when the next run is due.
7. **Record.** Set each changed issue's labels and comments. Add this run's comment to the Dispatch log issue. When a milestone moved, open a PR that updates `docs/STATUS.md`.
8. **Reply** to the owner in Chinese: what started, what merged or waits for the owner to merge, the open `needs-owner` issues, and the days since the last phone install. At 6 days or more, ask the owner to plug in the iPhone and run `scripts/phone-install.sh`, because the signature lapses at 7.

## Launch
- Workers: `delegate_task` with `isolation: "worktree"` and `role: "implementation"`.
- Reviews: `delegate_task` with `isolation: "shared"` and `role: "review"`, in the main checkout.
- REA analysts: `delegate_task` with `isolation: "shared"` and `role: "research"`, because REA is registered for the main checkout only (core 6). The analyst opens its PR from its own worktree (core 7) and takes the emulator slot.

| Thread | `target.model` |
|---|---|
| Worker, REA analyst | `claude-sonnet-5-5` |
| Review | `claude-opus-5-5` |

## Done when
- Every review this run started has finished, or the next run is due.
- Every `running` and `review` issue has a live thread or a new state.
- Every free slot is filled, or no eligible issue is left.
- The Dispatch log has this run's comment, and the owner has the reply.
