# Core 1: terms

Each term means one thing in every file of this repo. States and limits are in core 2 (`docs/core/02-data-model.md`); the order of a dispatch run is in core 3 (`docs/core/03-data-flow.md`).

## People and threads
- **Owner**: the person the app is for. Decides every rule change, account, payment and action that cannot be undone. Merges PRs until M1 is done.
- **Lead**: a T3 thread in this repo's main checkout. It dispatches, reviews, merges under core 7 and records. It writes no app code.
- **Dispatch run**: a lead thread started by the T3 schedule at 11:00 or 20:00 JST, or by the owner saying "dispatch". It moves the queue forward once and is then settled.
- **Worker**: a thread in its own worktree that does one issue and ends with a PR.
- **Review**: an Opus thread that judges one PR against its issue's Done when.
- **REA analyst**: a thread on mrid6 that observes Strong with REA and the Android emulator and writes what it saw in its own words.
- **@claude**: Claude Code in GitHub Actions, working an issue where the owner mentioned @claude. Leads leave those issues to it.
- **Settle**: end a finished thread in T3 after its results are in files or issues.

## Work
- **Issue**: one unit of work on GitHub, with Why, Done when and Notes. Its number is its id (#12).
- **Done when**: the complete list of checks a review approves against.
- **Attempt**: one worker run on an issue, recorded as an issue comment.
- **Decision**: a question only the owner answers, asked as a `needs-owner` issue. The answer becomes a rule in the matching file.
- **Dispatch log**: the pinned issue that gets one comment per dispatch run.
- **Milestone**: M0 workflow, M1 product core docs, M2 the app on the owner's iPhone, M3 the first version. STATUS holds their state.

## Shared resources
- **Slot**: room for one running worker, review or REA analyst thread. Core 2 sets the limit.
- **Emulator**: the Android emulator on mrid6 that runs Strong for REA analysts. While it runs, the slot limit drops to 1 (core 2).
- **Emulator memory limit**: the `available` memory in `free -m` that starting the emulator needs. A thread starts the emulator, and a lead launches an `emulator` issue, only at or above it. Core 6 sets it.

## Code and delivery
- **ci.sh**: the Linux checks, the same command in a worktree, on main and in the `linux` job.
- **ios job**: the app build and UI tests on GitHub's `xcode-27` runner, the only place the app compiles.
- **ci-fetch**: `scripts/ci-fetch.sh`, which downloads a CI run's logs and screenshots.
- **Unsigned IPA**: the app package each push to main uploads as a CI artifact.
- **Phone install**: `scripts/phone-install.sh`, run with the iPhone on USB. xtool signs the newest unsigned IPA with the free Apple ID; the signature lasts 7 days.

## REA
- **REA**: morluto/rea, a reverse-engineering MCP server and skill, installed for this project only.
- **Phase a**: black-box. Observe Strong's screens and behavior and write findings in `docs/research/strong/`.
- **Phase b**: white-box: decompiling and traffic. It starts after M3, and only after its own grilling round with the owner.
- **Raw material**: screenshots, logs, dumps and anything else taken from Strong. It stays in `~/rea-work/strong/`.

## History
Past attempts and how a decision was reached live in git history and closed issues. These files hold the current rules only.
