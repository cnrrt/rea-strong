# Decisions

Why each component and rule is here. A PR that adds, drops or swaps one writes its reason here, with the date of the decision. "Owner" marks the owner's answers from the grilling rounds on 2026-12-01. Sources for tool facts are in `docs/research/`. Research notes written before then cite the open questions D-1 to D-11; `git log -p docs/STATUS.md` shows them, and each answer is an entry below.

## Product

### For the owner's own use, not the App Store (owner, 2026-12-01)
The first version only has to run the owner's current 8-week plan. App Store review rules, a privacy policy and onboarding for strangers wait until the owner wants a store release.

### v1 scope (owner, 2026-12-01)
- In: the 4 templates on Monday, Tuesday, Thursday and Friday, with today's template shown on launch; weight and reps for each set, plus per-side, timed and as-many-reps-as-possible sets; the previous weight and reps beside each set; a rest timer; a hint to add 1 kg next time when every set reached the top of its rep range; each exercise's Chinese note from the plan; history; kg only.
- Out: exercise library search, supersets, the automatic week-8 deload, body weight and waist measurements, charts, Apple Watch, Health, importing Strong history, iCloud sync.

### English with Simplified Chinese (owner, 2026-12-01)
The UI is English with a zh-Hans translation that follows the phone's language. Exercise names stay English, as in the owner's plan.

### Own look with standard iOS controls (owner, 2026-12-01)
Features and flows follow Strong. Screens use standard iOS controls and colors the owner picks, because Strong's terms of service say "Our trademarks and trade dress may not be used in connection with any product or service without the prior written consent" ([terms](https://help.strongapp.io/article/179-strong-terms-of-service)).

### The name REA-Strong (owner, 2026-12-01)
REA stands for Reverse Engineer Anything, which is what the project does. The README states that the project is not affiliated with Strong Fitness PTE. LTD., and the repo holds no Strong logo, icon or screenshot. The name changes if Strong asks, or before an App Store release, where guidelines 4.1 and 5.2 cover copycat names.

### The plan is a file in the repo (owner, 2026-12-01)
Every build bundles it, and a plan change is a PR. It holds no body data because the repo is public. Importing a plan and editing it on the phone may come after v1. M1 picks the file's path and format.

### Storage is chosen in M1 (owner, 2026-12-01)
M1's data model layer chooses it, leaning to SwiftData. The app never builds on Linux (below), so SwiftData's lack of Linux support costs nothing.

### iPhone only, iOS 26.0 minimum (owner, 2026-12-01)
The owner's iPhone runs iOS 26. `TARGETED_DEVICE_FAMILY = 1` leaves out iPad layouts and iPad screenshots.

### Layouts for the owner's iPhone, not iPhone Duo (owner, 2026-12-09)
The SwiftUI Pro skill from #6 covers iPhone Duo, Apple's folding iPhone, in `references/resizability.md`. iPhone Duo identifies as a phone, and the app's space changes as it opens and closes. The app is for the owner's own use, and agents see its layouts only in the `ios` job's screenshots. So agents follow the rules in that file that apply on any iPhone, such as safe areas, the tab bar and toolbar, and system sheets, and skip the ones for iPhone Duo's two displays and its fold (#24). The rejected option was supporting iPhone Duo too. Whether the `ios` job's runner has an iPhone Duo simulator is not known, so agents might not see those layouts. If the owner's iPhone is or becomes an iPhone Duo, the question comes back.

### MIT license (owner, 2026-12-01)
Anyone may reuse the code if they keep the copyright notice.

## Build and test

### Builds run on GitHub's macOS runners (2026-11-29)
Both of the owner's machines run Linux. Standard runners cost nothing on a public repository, while a private one counts each macOS minute as 10. The cost: every iOS build waits for a remote job, and an agent sees the UI only through the screenshots that job uploads.

### No app builds on mrid6 (owner, 2026-12-01)
xtool and omarchy-apple-dev build iOS apps on Linux with the SDK from `Xcode.xip`. Sections 2.5 and 2.7 of the Xcode and Apple SDKs Agreement forbid using that SDK on non-Apple hardware. A Mac on the network would be the way to get local builds and simulators.

### Xcode 27.1 on the `xcode-27` runner (owner, 2026-12-01)
GitHub made the image generally available on 2026-10-15, and xtool's guide pairs Xcode 27.1 with Swift 6.4. `DEVELOPER_DIR` in `.github/workflows/ci.yml` pins it, so a runner image update cannot change the compiler under an open PR, and a move to a newer Xcode is its own PR. The image also holds simulator runtimes for a newer Xcode, so `scripts/ios-test.sh` picks one no newer than the selected Xcode's SDK. This replaces the 2026-11-29 pin to Xcode 26.6 on `macos-26`, which missed the `xcode-27` image.

### XcodeGen instead of a committed .xcodeproj (2026-11-29)
An agent on Linux can edit `project.yml` but has no Xcode to repair a broken `project.pbxproj`, and two branches that add files conflict in that file. XcodeGen regenerates the project on every CI run. The cost is one Homebrew install per run, and a person on a Mac runs `xcodegen generate` before opening Xcode. Tuist would add its own CLI and Swift manifests for a project with one app target.

### Logic in a Foundation-only Swift package (2026-11-29)
`Packages/WorkoutCore` builds with any Swift 6.2 or later toolchain, so its tests run on Linux in about a minute while the iOS job takes much longer. The app target holds SwiftUI views and all other code that needs an Apple SDK.

### WorkoutCore tests run in podman on mrid6 (owner, 2026-12-01)
Swift 6.4 from swift.org stops on Fedora 45, because its build system cannot parse the version string of Fedora's `ld`. `scripts/ci.sh` runs the tests in the official `swift:6.4.3-noble` image instead: the same Swift and Ubuntu release as the `linux` job, with no sudo and nothing installed on the host. Fedora's `swift-lang` 6.3.2 may come later if agents need `sourcekit-lsp`.

### Swift Testing for new tests (2026-11-29)
Swift Testing ships with Swift 6.4.3 and with Xcode. UI tests use XCTest, because `XCUIApplication` exists only in XCTest.

### Swift 6 mode, main actor by default in the app (2026-11-29)
The app target sets `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` and `SWIFT_APPROACHABLE_CONCURRENCY = YES`, the settings of Xcode 26's app template. WorkoutCore keeps Swift 6's default isolation because it has no UI code.

### Linters pinned with mise (2026-11-29)
`mise.toml` pins shellcheck 0.11.0 and actionlint 1.7.12, and the `linux` job installs the same versions with `jdx/mise-action`. ai-interviewer and jiadian pin their JDK the same way. `.github/actionlint.yaml` names `xcode-27` as a known runner label, because actionlint 1.7.12 predates it. Adding a Swift formatter is its own issue.

### `scripts/ci-fetch.sh` exits 4 when the download fails (owner, 2026-12-11)
`gh run download` can fail on a dropped connection, and `scripts/ci-fetch.sh` reported that as a run with no artifacts, so for a passed run it exited 0 and a review could pass without seeing any screenshot (#41). The owner chose to retry the download up to 3 times and then exit 4, a status of its own, and to add 4 to the exit statuses in core 7. A run that has no artifacts keeps its own message. The rejected options were exit 1 after the retries, which would mean either a failed run or a failed download, and no change, with each review left to notice that ci-fetch listed no screenshot. #47 makes the change.

### Runner cancels are not red rounds, and docs-only PRs skip `ios` (owner, 2026-12-11)
On 2026-12-11 GitHub cancelled five `ios` jobs because no `xcode-27` runner took them within 15 minutes. Four are in `docs/research/2026-12-11-github-macos-runner-queue.md` (#44), and the fifth is job 149305474623 on PR #42, cancelled at 01:26 JST (#30). The owner chose both of that note's proposals that change `docs/core/` (#46). Such a cancel counts neither as a red CI round nor as a failed attempt. A worker re-runs the job up to 3 times, and a dispatch run re-runs it on open PRs and in the newest run on `main`, because `scripts/phone-install.sh` installs the IPA of the newest successful run on `main` (core 2, 3 and 7). PRs whose files are all docs will skip `ios`. Up to 01:05 JST on 2026-12-11, 23 of the 33 `ios` job attempts on PRs were on such PRs. #48 adds the skip. The rejected options were the rule alone, the skip alone, and neither.

## Delivery

### A free Apple ID and a weekly install (owner, 2026-12-01)
The owner chose a separate free Apple ID over the US$99-a-year Apple Developer Program. `scripts/phone-install.sh` installs the newest unsigned IPA from `main` with `xtool install`, which signs it without the iOS SDK. The cost: a free signature lasts 7 days, so the owner plugs in the iPhone at least once a week, and Developer Mode stays on. xtool's password login uses private Apple APIs, and its guide suggests a throwaway Apple ID for it, so the owner's main Apple ID stays out of it.

### Unsigned IPA from main (2026-11-29, 2026-12-03)
A run on `main`, started by a push or by hand, leaves it only when the run's `ios` job passes and the run is not cancelled. GitHub keeps it for 30 days, and a manual run rebuilds it after it expires.

When pushes to `main` come while a run is going, that run finishes, and of the runs queued behind it only the newest builds. The others end `cancelled` with no jobs, as runs 48231154200 and 48231175774 did on 2026-12-09. `scripts/phone-install.sh` takes the IPA from the newest green run, so a skipped build costs the phone nothing.

## REA

### Phase a now, phase b after M3 (owner, 2026-12-01)
Phase a observes Strong as a user would and writes findings in the analyst's own words. Phase b decompiles and captures traffic, and it starts only after M3 and its own grilling round. Apple's standard EULA forbids users to "reverse-engineer, disassemble, attempt to derive the source code" of an app ([EULA](https://www.apple.com/legal/internet-services/itunes/dev/stdeula/)), and the repo is public, so nothing decompiled or captured enters it. Phase b's limits are in core 4.

### REA for this project only, pinned (owner, 2026-12-01)
REA's own setup registers it for every project. Here `claude mcp add --scope local` registers `rea-agents@7.0.0` for the main checkout only, and its skill stays out of git, so neither the owner's other projects nor `@claude` on GitHub can call it.

### Strong runs in the Android emulator (owner, 2026-12-01)
REA has no iOS support, and Strong has an Android app from the same company. The emulator uses a throwaway Google account, and the owner's own Strong account never signs in there, so the owner's history and subscription stay out of reach.

### Strong signs in with Google, using the throwaway account (owner, 2026-12-10)
Strong v6.3.1 opens on a sign-in screen and cannot be used without an account (#10, attempt 1). The screen offers Register, Log in, and Continue with Google, Facebook or Apple. The owner chose Continue with Google with the throwaway Google account that is already signed in on the emulator (#38). The analyst types nothing, and the project gets no new secret. Signing in this way accepts Strong's terms for the throwaway account. The rejected options were a new Strong account registered with a username, password and email from the owner, and phase a with no account, from Strong's help center and the owner's CSV only. #10's second attempt signed in this way on 2026-12-10. The first try returned to the welcome screen, and the second worked. The cause of the first failure is not known. If Strong refuses the sign-in later, the question goes back to the owner.

## How agents work

### The queue is GitHub Issues (owner, 2026-12-01)
`main` takes changes only through PRs, so state that changes several times a day lives in issue labels and comments instead of files. The owner can write an issue from the phone. `@claude` (`anthropics/claude-code-action`) works the issues the owner mentions it in, on the owner's Claude subscription through `claude setup-token`. REA and the emulator exist only on mrid6, so REA work stays in T3.

### Lead, workers, reviews and dispatch runs (owner, 2026-12-01)
The model is interview-preparation's, where threads end without losing work because the rules and the state live outside chat. Dispatch runs at 11:00 and 20:00 JST fall between interview-preparation's 09:00, 13:00 and 17:00. There are 2 slots, and 1 while the emulator runs, because the threads and the emulator share mrid6's memory with the owner's programs. Workers and REA analysts use Sonnet 5.5; reviews use Opus 5.5.

### The owner merges until M1 (owner, 2026-12-01)
Until the product docs exist, the owner checks each change. After M1, the lead merges a PR once a review approved it and both checks passed, so updates reach the phone without waiting on the owner. omarchy-apple-dev's `AGENTS.md` works the same way.

### One worktree and one PR per change (2026-11-29)
From the owner's other projects (interview-preparation `guide/core/07-code-flow.md`), which follow Theo's "You're using AI agents wrong" (https://sozai.app/transcript/using-ai-agents-wrong/). There is no `merge.sh`: the iOS check runs only on GitHub, so `main` moves through GitHub's squash merge after both checks pass.

### English docs, Chinese replies (owner, 2026-12-01)
As in interview-preparation.

### Swift skills for agents (owner, 2026-12-01)
Paul Hudson's SwiftUI Pro, Swift Testing Pro and Swift Concurrency Pro, each read and license-checked first, then committed under `.claude/skills/` at a pinned commit, so `@claude` runs get them too. SwiftData Pro follows if M1 picks SwiftData. They arrive in their own PR.

Added 2026-12-05 in the PR that closes #6. Each skill is MIT licensed (Copyright 2026 Paul Hudson), and its `LICENSE` sits in the skill's folder. The folder holds the source repo's `SKILL.md` and `references/` at these commits:

| Skill | Source repo | Commit |
|---|---|---|
| `swiftui-pro` 2.0.0 | [twostraws/SwiftUI-Agent-Skill](https://github.com/twostraws/SwiftUI-Agent-Skill) | `f2920b63995263f57b3e198674e89a602efba6d2` |
| `swift-testing-pro` 1.0 | [twostraws/Swift-Testing-Agent-Skill](https://github.com/twostraws/Swift-Testing-Agent-Skill) | `2d6bba14a3c8bf3694f218b92fffe617c41ae43e` |
| `swift-concurrency-pro` 1.0 | [twostraws/Swift-Concurrency-Agent-Skill](https://github.com/twostraws/Swift-Concurrency-Agent-Skill) | `bee3f69ba17142da148d3c5406f148ed62592b69` |

The copies leave out the repos' plugin packaging (`.claude-plugin/`, the nested `skills/` copy), `agents/openai.yaml` and the icons. The files are not edited, so they are not in the style of the `unslop` skill, and where they disagree with `AGENTS.md`, `docs/core/` or `project.yml`, those win. The PR for #6 lists the disagreements. An update copies the new commit over the folder and changes the commit here.

### The repo's files win over a conflicting skill (owner, 2026-12-05)
The three Swift skills from #6 are committed unedited, and PR #22's body lists 19 of their instructions that conflict with `AGENTS.md`, `docs/core/` or `project.yml`, such as iOS 27 as the default target, asking the user in chat, and a review format that differs from core 3's verdict. A thread that loads a skill reads `AGENTS.md` and the core files, not PR bodies, so the PR body's handling of each conflict did not reach it (#25). One line in `AGENTS.md` covers every conflict, and the copies stay identical to their pinned commits. The line also says what a review does with a skill's findings outside the issue's Done when and the core files: they are notes and leave the verdict as it is. The rejected options were editing the copies to drop the conflicting instructions, which every upgrade would have to repeat, and no rule, which left each thread to judge each conflict.
