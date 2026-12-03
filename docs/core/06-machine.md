# Core 6: machine and secrets

What mrid6 has, what agents may start on it, and where accounts and secrets live. The slot limits are in core 2, `docs/core/02-data-model.md`.

## mrid6
- A MECHREVO Jiaolong MRID6 running Fedora Linux 45 on x86_64, with 16 CPU threads, 15 GB of RAM and 8 GB of zram swap. The owner's own programs share that memory, and free memory changes all the time. Read `free -m` before a launch or a heavy job (core 3), and write no free-memory number as a fixed fact.
- There is no Mac, no iOS SDK and no iOS simulator. The app compiles only in the `ios` job (core 4).

## Tools
Run `<tool> --version` for the installed version. The pinned versions below are decisions; change them in a PR.

| Tool | Used for |
|---|---|
| `gh`, signed in as `cnrrt` | issues, PRs, CI runs and artifacts |
| mise | shellcheck 0.11.0 and actionlint 1.7.12 from `mise.toml`. When they are not on PATH, run `mise exec -- scripts/ci.sh` |
| rootless podman | the WorkoutCore tests in `docker.io/library/swift:6.4.3-noble`, which `scripts/ci.sh` uses when `swift` is not on PATH |
| `idevice_id` and usbmuxd | finding the iPhone on USB |
| xtool 1.24.0, the Linux AppImage | `xtool install` in `scripts/phone-install.sh`, nothing else (core 4) |
| `adb` | reaching the Android emulator, for REA |
| Android SDK: command-line tools, emulator, a Google Play system image | running Strong. Installed under the home directory without sudo. The setup issue records the path here |
| node and npx, from mise | running REA |

Swift is not installed on the host, because Swift 6.4 from swift.org cannot parse the version of Fedora 45's `ld` (`docs/research/2026-12-01-linux-ios-tools.md`). If agents need `sourcekit-lsp` later, the owner installs Fedora's `swift-lang`.

## REA install
- Registered with `claude mcp add --scope local`, run in the main checkout, at `rea-agents@7.0.0`. Local scope keeps it out of the owner's other projects and out of `@claude` on GitHub. It is registered for the main checkout's path, so REA analysts run there (core 3).
- REA's skill sits in the main checkout's `.claude/skills/reverse-engineer-anything/`, which `.gitignore` keeps out of the repo.
- REA's global `setup` command stays unused, because it writes to `~/.claude.json` and `~/.claude/skills/` for every project.
- The setup issue records the exact commands here.

## What agents may start
- The emulator: only the thread that holds the emulator issue, one emulator at a time. The thread that starts it closes it before it ends, so the slot opens again.
- Containers: only the Swift test container that `scripts/ci.sh` starts with `--rm`. Every other container belongs to the owner. When memory runs short, tell the owner instead of stopping someone else's program.
- The iPhone: the owner runs `scripts/phone-install.sh`. An agent runs it only when the owner asks in that thread.

## Paths
| Path | Holds |
|---|---|
| `~/.t3/projects/rea-strong` | the main checkout |
| `../rea-strong-wt/<branch>` | a worktree made by hand. `delegate_task` picks its own path |
| `~/rea-work/strong/<issue>/` | REA raw material, outside every repo |
| `~/.local/state/rea-strong/last-phone-install` | the last phone install: time, commit, run id |
| `.ci/` in each checkout | script output, ignored by git |

## Accounts and secrets
The owner signs in to each account, and agents use the session the owner left in each tool.

| Account or secret | Kept in |
|---|---|
| GitHub `cnrrt` | `gh`'s entry in the system keyring |
| the signing Apple ID: free, and separate from the owner's main Apple ID | xtool's own store (`xtool auth login`) |
| the throwaway Google account | Google Play inside the emulator |
| a Strong account, only if Strong asks for one: new, never the owner's own | Strong inside the emulator |
| `CLAUDE_CODE_OAUTH_TOKEN`, made by `claude setup-token` | the repo's GitHub Actions secrets |

Their values never go into a tracked file, a log, a commit, an issue, a PR, a launch message or chat.
