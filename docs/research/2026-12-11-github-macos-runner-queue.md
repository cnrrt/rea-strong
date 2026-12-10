# `ios` jobs that end cancelled with no runner (2026-12-11)

Question from issue #44: why did four `ios` jobs on the `xcode-27` runner end `cancelled` before any step ran, and what would help? Each line says whether it is verified (read from the named source on 2026-12-11 JST), reported by a named source, inferred, or proposed. Times are JST.

## Summary
- This account can run 5 macOS jobs at once on GitHub-hosted runners, if it is on the Free or Pro plan. The plan itself could not be read.
- GitHub's docs name no limit for the `xcode-27` label. This repo has had 4 `xcode-27` jobs running at once.
- GitHub's docs give no queue limit for GitHub-hosted runners. A runner-images maintainer says a macOS job that no machine takes is cancelled after 15 minutes. All four jobs ended 900 or 901 seconds after they were queued.
- Inferred: the account's limit did not cause the four cancellations, and GitHub was short of runners for them. The cause is not confirmed. Of the incidents on GitHub's status page, one overlaps the four jobs' waits, and it covers 00:47 to 00:50 on 12-11, the last three minutes of one wait.

## Limits in GitHub's docs
- Verified: macOS jobs that can run at once, on standard runners: 5 on Free, Pro and Team, 50 on Enterprise. Standard and larger runners share this limit. GitHub Support can raise it ([Actions limits](https://docs.github.com/en/actions/reference/limits#job-concurrency-limits-for-github-hosted-runners)).
- Verified: the total across all runner types is 20 jobs on Free and 40 on Pro (same page).
- Verified: `xcode-27` is in the table of standard runners for public repositories (3-core M1, 7 GB), and standard runners are free and unlimited there ([runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners)). `cnrrt/rea-strong` is public and owned by a personal account (`gh api repos/cnrrt/rea-strong`).
- Verified: `gh api user` returned `plan: null` with the token on mrid6, so the account's plan was not read.
- Inferred: personal accounts have the Free or Pro plan ([GitHub's plans](https://docs.github.com/en/get-started/learning-about-github/githubs-plans)), so the macOS limit is 5.
- Verified: the limits page, the runner reference and the [larger runners reference](https://docs.github.com/en/actions/reference/runners/larger-runners) name no limit for a single standard label.
- Verified: the limits page gives a job queue time only for self-hosted runners (24 hours). For GitHub-hosted macOS runners it says that "during periods of high demand, jobs that run on macOS runners may take longer to start".
- Reported: a [runner-images maintainer](https://github.com/actions/runner-images/issues/15291#issuecomment-7035028373) wrote on 2026-11-20 that these jobs "are cancelled because no machine becomes available in time", that this is "a capacity issue with the macOS hosted runners", and that the cancel after 15 minutes is automatic. On [2026-11-13](https://github.com/actions/runner-images/issues/15291#issuecomment-6828064085) the same person wrote that `timeout-minutes` does not cause it.

## This repo's run history
Counted from `gh api repos/cnrrt/rea-strong/actions/runs` and each run's `jobs?filter=all`, up to 01:05 on 2026-12-11. A job's wait is `started_at` minus `created_at`.

### The four cancelled jobs
Each has no steps, an empty `runner_name`, and one annotation: "The job was not acquired by Runner of type hosted even after multiple attempts". All times are on the night from 2026-12-10 to 12-11.

| Job | Run, attempt, PR | Queued | Cancelled | Other `ios` jobs of this repo in those 15 minutes |
|---|---|---|---|---|
| 149250949563 | 48574416981, 1, #42 | 23:58:44 | 00:13:44 | Job 149253301361 was queued at 00:01:53, got a runner in 2 s and ran until 00:11:19 |
| 149255649254 | 48575743858, 1, #43 | 00:05:00 | 00:20:00 | Job 149253301361 ran until 00:11:19. None ran from then to 00:20:00 |
| 149265441024 | 48574416981, 2, #42 | 00:17:55 | 00:32:56 | None ran |
| 149278721293 | 48575743858, 2, #43 | 00:35:17 | 00:50:17 | Job 149278688864, queued 3 s earlier, got a runner at 00:40:17 and ran until 00:50:24 |

- Verified: on the first attempt of both runs, the `linux` job got a runner within 3 s.
- Verified: the third attempt of each run got a runner and passed. Job 149278688864 waited 303 s. Job 149291713251 was queued at 00:53:33 and waited 7 s.
- Verified: none of the four left an `ios` log, so whether GitHub ever assigned them a machine is not known.
- Verified: no other repository owned by `cnrrt` had a workflow run active between 23:00 on 12-10 and 00:58 on 12-11 (`gh api repos/<repo>/actions/runs` for each one).

### Concurrency and waits
- Verified: 4 `xcode-27` jobs of this repo ran at once from 13:55:37 to 13:58:58 on 2026-12-09 (jobs 148054956797, 148057731152, 148057768993 and 148058231987).
- Verified: from 12-03 to 01:05 on 12-11 there were 42 `xcode-27` job attempts. 38 got a runner, 34 of them within 7 s, and 37 ran a step. The other four waited 57 s (12-07), 135 s (12-10), 355 s (12-10) and 303 s (12-11).
- Verified: 5 attempts never ran a step. Four are in the table above. The fifth, on 12-03, got a runner 3 s after it was queued and ended 8 min 33 s later, in the second that the jobs of a newer run of the same PR were created. Its annotation is a concurrency cancel: "Canceling since a higher priority waiting request for ci-refs/pull/1/merge exists".
- Verified: job 149140489922 on `main` waited 355 s on 12-10. For the last 182 s of that, no other `ios` job of this repo was running.

## Cause
- Inferred: the account's macOS limit did not hold these jobs back. At most one other macOS job of the account ran during any of the four windows, the limit is 5, and 4 `xcode-27` jobs had run at once on 12-09.
- Inferred: GitHub had too few macOS runners for them. The annotation is the one the maintainer put down to capacity. Job 149278688864 waited 303 s while no other macOS job of the account was running.
- Reported: other repos saw the same annotation on `xcode-27` on [12-04](https://github.com/orgs/community/discussions/214701), [12-05](https://github.com/actions/runner-images/issues/15291#issuecomment-7420316234) and [12-08](https://github.com/orgs/community/discussions/215053). The maintainer's comments are from November and name `macos-15`, `macos-26` and `macos-15-intel`.
- Not confirmed: [githubstatus.com](https://www.githubstatus.com) listed no incident for 12-10 or 12-11 when read at 00:57 on 12-11, and showed Actions as operational. The maintainer says the page does not report single runner labels.
- Verified later: GitHub wrote "Incident with Multiple GitHub Services" (https://stspg.io/hq5y3z9g58bs) at 01:44:29 on 12-11, already resolved, and dated it 01:00. Its page says "Posted Dec 10, 2026 - 16:00 UTC", which is 01:00 on 12-11. The 01:44:29 is the update's `created_at` in https://www.githubstatus.com/api/v2/incidents.json, read at 05:29 on 12-11. The update says that between 15:47 and 15:50 UTC, 00:47 to 00:50 on 12-11, users may have seen errors across GitHub.com, Actions and the APIs. Of the four cancels, only PR #43's attempt 2, queued from 00:35:17 to 00:50:17, overlaps it.
- Verified later: the same API lists "Disruption with some GitHub services" (https://stspg.io/63dlnl09zxzw) from 02:16:56 to 02:32:26 on 12-11, with impact `critical`, for Issues, Pull Requests and Actions. At 02:23:41 it said "Actions is experiencing degraded performance". It began after all four cancels, and no run of this repo was active during it. No other incident in the API's list, which went back to 10-27, overlaps the four waits.
- Not known: whether the 15-minute cancel also applies to a job that is waiting on the account's concurrency limit.

## Changes that would help
All of these are proposals. None was applied.

| Change | Changes `docs/core/`? |
|---|---|
| 1. Re-run the cancelled job | No |
| 2. A rule for workers and leads about this annotation | Yes, owner decides |
| 3. Skip the `ios` job on PRs that change only docs | Yes, owner decides |
| 4. A workflow that re-runs the job by itself | No |

### 1. Re-run the cancelled job
- Proposed: when the run has completed, check the annotation with `gh api repos/cnrrt/rea-strong/check-runs/<job id>/annotations`, then run `gh run rerun <run id> --failed`.
- Verified: attempts 2 and 3 of the two runs above re-ran `ios` and kept the passed `linux` result. A run can be re-run for 30 days, at most 50 times ([re-running jobs](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/re-run-workflows-and-jobs)).
- Reported: re-running "doesn't reliably help" and can take several attempts (the maintainer, 2026-11-20).

### 2. A rule for workers and leads
- Proposed: an `ios` job that ends cancelled with this annotation counts neither as one of the 5 red CI rounds nor as a failed attempt. A worker re-runs it up to 3 times, then reports the run id and ends. The next dispatch run re-runs it.
- Proposed: a dispatch run also re-runs the newest run on `main` if it ended this way. `scripts/phone-install.sh` takes the newest successful run on `main`, so it would otherwise install an older commit without saying so (verified from the script).
- This changes the CI limit in core 2, the Checks section of core 7 and the dispatch steps in core 3.

### 3. Skip `ios` on PRs that change only docs
- Verified: 23 of the 33 `ios` job attempts on PRs so far were for branches whose PR changes only Markdown, `docs/` or `.claude/`. Two of the four cancelled jobs were such a case (PR #42).
- Verified: a job skipped by an `if` condition reports success to a required check. A workflow skipped by a path filter leaves the check pending and blocks the merge ([required checks](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks#handling-skipped-but-required-checks)).
- Proposed: a small Ubuntu job lists the changed files, and `ios` is skipped when all of them are on a list of doc paths. `ios` still runs if that job fails. Use a list of doc paths, because every build will bundle the training plan file from this repo (core 4).
- Proposed: skip only on `pull_request`. On `main`, the `ios` job builds the IPA that `phone-install.sh` downloads.
- This changes `ci.yml`, the Checks section of core 4 ("Both run on every PR") and of core 7. It does nothing for PRs that change the app.

### 4. A workflow that re-runs the job by itself
- Reported: a user [proposes](https://github.com/actions/runner-images/issues/15291#issuecomment-7235505344) a `workflow_run` workflow with `actions: write`, and says it re-runs only jobs that never got a machine.
- Verified: the proposed workflow counts the run's jobs that ended `cancelled` with no steps, and if any did, it runs `gh run rerun "$RUN_ID" --failed`. `gh run rerun --help` (gh 2.104.0) says `--failed` reruns "only failed jobs, including dependencies", so a job in the same run that failed a test runs again too.
- Verified: `workflow_run` fires only when the workflow file is on the default branch ([events](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#workflow_run)).
- Not tested: whether it fires again after a re-run that was requested with `GITHUB_TOKEN`.
- Proposed: wait. It adds a workflow with write access, and 1 and 2 may be enough. It would need an entry in `docs/decisions.md`.

## Changes that would not help
- A longer `timeout-minutes`. Reported: it "only starts counting once the job is running on a machine" ([the same user](https://github.com/actions/runner-images/issues/15291#issuecomment-7235505344)), and the maintainer says it does not cause the cancel.
- Fewer slots, or another `concurrency` setting in `ci.yml`. Inferred: neither helps, because the account's limit did not hold the jobs back.
- Moving to `macos-26`. Verified: that loses Xcode 27.1, because its [image](https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md) (20261130.0538.1) stops at Xcode 26.6. Reported: the maintainer saw the shortage on `macos-26` too.
- Moving to `xcode-27-xlarge`. Verified: it is a larger runner. The concurrency table lists larger runners only for Team and Enterprise, and they are billed even on public repositories ([Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)). Accounts and payments are the owner's.
