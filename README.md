<img src="assets/icon.svg" width="64" height="64" alt="">

# REA-Strong

An open-source iPhone app for logging strength workouts, written by AI coding agents. REA stands for Reverse Engineer Anything ([morluto/rea](https://github.com/morluto/rea)): the agents use it to observe how the Strong workout app behaves, then write their own app with the same functions for one person's training plan. It is pre-alpha. The repo holds the build pipeline and a placeholder screen ([status](docs/STATUS.md)).

REA-Strong is not affiliated with or endorsed by Strong Fitness PTE. LTD., the maker of Strong. The repo contains none of Strong's code, icons, images or text.

## Build

On a Mac with Xcode 27.1:

```sh
brew install xcodegen
xcodegen generate          # writes REAStrong.xcodeproj from project.yml
open REAStrong.xcodeproj
```

`scripts/ios-test.sh` runs the same steps as CI: the WorkoutCore tests, the app build, and the UI tests on a simulator.

Linux has no iOS SDK. There, `scripts/ci.sh` checks the shell scripts and workflow files and runs the WorkoutCore tests, with the host's Swift or, without one, in the `swift:6.4.3-noble` container through podman. GitHub Actions builds the app.

```sh
mise install               # shellcheck and actionlint at the versions in mise.toml
scripts/ci.sh
```

## Install on an iPhone

This route needs no paid developer account and works from Linux.

`scripts/owner-setup.sh` walks through the first-time steps below, asks you to create the signing Apple ID, sets the `CLAUDE_CODE_OAUTH_TOKEN` secret for `@claude`, and skips what is already done.

1. Install [xtool](https://github.com/xtool-org/xtool) and sign in with a free Apple ID: `xtool auth login`.
2. Turn on Developer Mode on the iPhone (Settings > Privacy & Security > Developer Mode).
3. Plug in the iPhone and run `scripts/phone-install.sh`. It downloads the newest unsigned IPA from `main`, and `xtool install` signs and installs it.

A free signature lasts 7 days, so run the script at least once a week. Reinstalling keeps the app's data.

## How changes land

Work is queued as GitHub Issues. Each issue gets its own branch, worktree and pull request. The `linux` job runs `scripts/ci.sh`, and the `ios` job builds the app on the `xcode-27` runner, runs the UI tests and uploads their screenshots. A pull request that changes only docs skips `ios`, which counts as passing. Every pull request merges by squash once both checks pass and a review approves it. A run on `main` leaves an unsigned IPA, kept as a workflow artifact for 30 days, only when its `ios` job passes and the run is not cancelled. Coding agents start from [AGENTS.md](AGENTS.md).

## Docs

- [docs/STATUS.md](docs/STATUS.md): milestones and what waits on the owner
- [docs/decisions.md](docs/decisions.md): why each component and rule is here
- [docs/core/](docs/core/): how agents work on this repo
- [docs/research/](docs/research/): tool investigations, and findings about Strong under `strong/`

## License

[MIT](LICENSE)

Created in [T3 Code](https://t3.codes).
