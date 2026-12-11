# Core 4: architecture

What the code is made of, how a build reaches the owner's iPhone, and how REA studies Strong. The reason for each part is in `docs/decisions.md`. Tools and accounts on mrid6 are in core 6, `docs/core/06-machine.md`; how a change reaches `main` is in core 7, `docs/core/07-code-flow.md`.

## Code
| Path | Holds | Compiles in |
|---|---|---|
| `Packages/WorkoutCore/` | Foundation-only logic and its Swift Testing tests | `scripts/ci.sh` (mrid6 and the `linux` job) and the `ios` job |
| `App/` | SwiftUI views and all other code that imports an Apple-only framework | the `ios` job |
| `AppUITests/` | XCTest UI tests | the `ios` job |
| `project.yml` | the XcodeGen spec: one iPhone app target, iOS 26.0 minimum, Swift 6 with main-actor isolation by default | the `ios` job runs `xcodegen generate` |

Logic that needs no Apple framework goes in WorkoutCore, where its tests run on mrid6 in about a minute. A UI test keeps a named screenshot of each screen it checks (`XCTAttachment` with `lifetime = .keepAlways`). Those screenshots are the only way an agent sees the app. Layouts target the owner's iPhone. From the SwiftUI Pro skill's `references/resizability.md`, follow the rules that apply on any iPhone and skip the ones for iPhone Duo's two displays and its fold (`docs/decisions.md`).

## Checks
Both run on pushes to `main` and on manual runs, and a PR merges only when both pass. On a PR, `linux` always runs. `ios` is skipped when every file the PR changes is on the list of doc paths in the `changes` job of `.github/workflows/ci.yml`, and GitHub counts the skipped check as passed. `ios` also runs when that job fails. A file that a build bundles, such as the training plan, stays out of the doc paths. When pushes to `main` come quickly, a running run finishes, and of the runs queued behind it only the newest runs. The others end `cancelled`.

| Check | Runs | On |
|---|---|---|
| `linux` | `scripts/ci.sh`: shellcheck, actionlint, the WorkoutCore tests | `ubuntu-24.04` |
| `ios` | `scripts/ios-test.sh`: the WorkoutCore tests, the app build, the UI tests on an iPhone simulator | the `xcode-27` runner with Xcode 27.1 |

The `ios` job uploads the `ios-test` artifact: `summary.json`, `xcodebuild.log`, and the screenshots under `attachments/`. `scripts/ci-fetch.sh` downloads it. A run that skips `ios` has no artifacts, so its PR has no screenshots. `DEVELOPER_DIR` in `.github/workflows/ci.yml` pins Xcode, and a move to a newer Xcode is its own PR.

## From main to the iPhone
1. In a run on `main`, after the tests pass, the `ios` job also runs `scripts/ios-ipa.sh` and uploads the `unsigned-ipa` artifact, which GitHub keeps for 30 days. The run leaves that artifact only when its `ios` job passes and the run is not cancelled.
2. The owner plugs in the iPhone and runs `scripts/phone-install.sh`. It downloads the IPA from the newest green run on `main`, and `xtool install` signs it with the signing Apple ID and installs it.
3. The signature lasts 7 days. After that the app stops opening until the next install, and its data stays. xtool prefixes the bundle ID with `XTL-<team ID>`, and the team ID belongs to the signing Apple ID, so each install replaces the same app.
4. The script writes the install time to `~/.local/state/rea-strong/last-phone-install`, which dispatch runs read (core 3).

When `main` has had no push for 30 days, the artifact has expired. `gh workflow run ci.yml --ref main` builds a new one.

## The training plan
The owner's plan, 4 templates for Monday, Tuesday, Thursday and Friday, is a file in this repo that every build bundles. It holds exercises, sets, reps, rest times and Chinese notes, and no body data, because the repo is public. A plan change is a PR like any other. M1's data model layer picks the file's path and format.

## REA
REA is morluto/rea, an MCP server and skill for reverse engineering. It is pinned to `rea-agents@7.0.0` and registered for the main checkout only (core 6). Its subject is Strong's Android app (`io.strongapp.strong` on Google Play) in the emulator on mrid6, because REA has no iOS support.

### Phase a: black-box, now
- An REA analyst uses Strong the way a person would. T3's device tools tap and swipe: `device_list`, then `device_open`, then the `agent-device` command it returns. REA reads the screen, `logcat` and the package details from `dumpsys`.
- Strong runs under the throwaway Google account that is signed in to Google Play on the emulator (#9). The owner's own Strong account stays out of the emulator. Strong asks for an account, so the analyst taps Continue with Google and picks that throwaway account (#38, `docs/decisions.md`).
- Other sources: Strong's public help center, and a CSV the owner exports from their own account, which stays in `~/rea-work/strong/`.
- Raw material goes to `~/rea-work/strong/<issue>/`. Findings go to `docs/research/strong/<topic>.md`, in the analyst's own words: each screen, the steps between screens, the terms Strong shows, and what each control does. The repo gets no images and no copied text.

### Phase b: white-box, after M3
Pulling the APK, decompiling it with JADX or Apktool, and capturing its traffic. Phase b starts only after its own grilling round with the owner. Already decided: its output stays outside the repo, Strong Pro's paywall stays in place, other users' data stays untouched, and traffic stays at the level of normal use. That round decides whether the work is clean-room.

## Not used
- App builds on mrid6, with xtool or omarchy-apple-dev. Both need the iOS SDK, and the Xcode license allows it only on Apple hardware.
- TestFlight and the paid Apple Developer Program. The owner chose the free Apple ID route.
- A committed `.xcodeproj`. XcodeGen writes it from `project.yml` on every `ios` run.
