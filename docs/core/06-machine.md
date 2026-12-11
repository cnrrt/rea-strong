# Core 6: machine and secrets

What mrid6 has, what agents may start on it, and where accounts and secrets live. The slot limits are in core 2, `docs/core/02-data-model.md`.

## mrid6
- A MECHREVO Jiaolong MRID6 running Fedora Linux 45 on x86_64, with 16 CPU threads, 15 GB of RAM and 8 GB of zram swap. The owner's own programs share that memory, and free memory changes all the time. Read `free -m` before a launch or a heavy job (core 3), and write no free-memory number as a fixed fact.
- There is no Mac, no iOS SDK and no iOS simulator. The app compiles only in the `ios` job (core 4).
- At 01:10 JST on 2026-12-11 the system journal, which holds the kernel's and systemd-oomd's lines, reached back to the start of boot -2 at about 13:53 JST on 2026-12-07 (`journalctl --system --list-boots`). The first lines of each boot carry a time 9 hours ahead, so that boot's first line is stamped 22:52:55 JST. User 1000's journal reached back to 01:10:10 JST on 2026-12-07 (`journalctl --user --list-boots`), and `journalctl -k -b -3` printed `-- No entries --`. The system journal took 339M and user 1000's 546.3M, and plain `journalctl --list-boots` and `--disk-usage` count both together (885.3M). Older entries, such as systemd-oomd's from 2026-12-05, are gone, and why is not known. A thread that cites journal lines copies them into the issue the same day.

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
| Android SDK at `~/Android/Sdk`: command-line tools, emulator, platform-tools, Android 14 Google Play x86_64 image | running Strong. Installed without sudo. The AVD is `strong-api34`. Commands are under Android emulator |
| node and npx, from mise | running REA. REA 7.0.0 declares `engines.node` as `^22.23.4 \|\| ^24.22.1 \|\| >=26.12.1`, and REA runs on node 24.22.3. `mise install node@24.22.3` (2026-12-04 21:15:59) repointed the `lts`, `latest` and `24` links in `~/.local/share/mise/installs/node/` to 24.22.3. Every directory without its own node pin therefore moved from node 24.18.0 to 24.22.3: `mise current node` prints 24.22.3 outside the repo. The global mise config file (`node = "lts"`) is unchanged, and 24.18.0 is still installed |

Swift is not installed on the host, because Swift 6.4 from swift.org cannot parse the version of Fedora 45's `ld` (`docs/research/2026-12-01-linux-ios-tools.md`). If agents need `sourcekit-lsp` later, the owner installs Fedora's `swift-lang`.

## Android emulator
Installed for issue #8 under the home directory without sudo. The SDK went in on 2026-12-04, and the AVD on 2026-12-05. Downloads from `dl.google.com` dropped the connection several times, so the system image went through `curl -C -` and its SHA-1 was checked against Google's manifest.

| Item | Value |
|---|---|
| SDK path | `~/Android/Sdk` (command-line tools 24.0 in `cmdline-tools/latest`, emulator 37.3.10, platform-tools 37.0.3) |
| System image | `system-images;android-34;google_apis_playstore;x86_64`, revision 14 (Android 14, with Google Play) |
| AVD | `strong-api34`, device profile `pixel_7`, files in `~/.android/avd/strong-api34.avd` |
| AVD settings | 2 GB RAM, 4 cores, 10 GB data partition, `PlayStore.enabled=yes`, `hw.gpu.enabled=yes` |

Install, run once. `sdkmanager` here is a wrapper around Google's Android CLI. It finds the SDK root itself when the script sits in `<sdk>/cmdline-tools/latest/bin`, as it does below. `--sdk_root` is needed only when the script sits elsewhere, and the commands below pass it anyway.
```sh
export ANDROID_SDK_ROOT=$HOME/Android/Sdk
mkdir -p $ANDROID_SDK_ROOT/cmdline-tools ~/Android/dl && cd ~/Android/dl
curl -fL -C - -O https://dl.google.com/android/repository/commandlinetools-linux-17093898_latest.zip
sha1sum commandlinetools-linux-17093898_latest.zip   # 004febf4fc1c08a429c3a8bb9811ce5b48c69652
unzip -q commandlinetools-linux-17093898_latest.zip -d tmpx
mv tmpx/cmdline-tools $ANDROID_SDK_ROOT/cmdline-tools/latest && rmdir tmpx
SM=$ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager
yes | $SM --sdk_root=$ANDROID_SDK_ROOT --licenses
$SM --sdk_root=$ANDROID_SDK_ROOT platform-tools emulator "system-images;android-34;google_apis_playstore;x86_64"
echo no | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/avdmanager create avd \
  --name strong-api34 --package "system-images;android-34;google_apis_playstore;x86_64" --device pixel_7
sed -i 's/^PlayStore.enabled=.*/PlayStore.enabled=yes/; s/^hw.gpu.enabled=.*/hw.gpu.enabled=yes/' \
  ~/.android/avd/strong-api34.avd/config.ini
```
- `avdmanager` wrote `PlayStore.enabled=no` for this Google Play image, so the `sed` line is needed.
- When `sdkmanager` loses the connection on the 1.5 GB image, it restarts the file from zero. Download `https://dl.google.com/android/repository/sys-img/google_apis_playstore/x86_64-34_r14.zip` with `curl -C -`, check its SHA-1 (`01d32617fd1937e540faf8731d70cf50e35af854`), copy it to `$ANDROID_SDK_ROOT/.sdk/arch/01d32617fd1937e540faf8731d70cf50e35af854`, and run the `sdkmanager` install again. It then unpacks from that file.
- T3's `device_list` lists the AVD and `device_open` boots it. `emulator -accel-check` reports "KVM (version 12) is installed and usable", and the emulator process holds `/dev/kvm` open.
- The emulator is large, about 3.2 GB resident. A run on 2026-12-05 is in `docs/runs/2026-12-05-8.md`: with the owner's programs running, the kernel killed the emulator for lack of memory, and that also stopped T3 Code. T3's `device_open` starts the emulator inside T3 Code's systemd scope, and that scope had `OOMPolicy=stop`. The owner's answer in #23 added the memory limit and the drop-in below.
- Emulator memory limit: 4096 MB. A thread starts the emulator only while `free -m` shows at least that much `available`. Below it, the thread gives the owner the number, and the owner closes programs before the session. In #8's run, the boot that started at 2707 MB with full swap was killed, and the boot at 3670 MB survived.
- T3 Code's scope: a systemd user drop-in sets `OOMPolicy=continue`, so that systemd leaves the rest of the scope running when the kernel's OOM killer kills one process in it, such as the emulator. On 2026-12-09 T3 Code's scope still ended after such a kill (below). Set up on 2026-12-05:
```sh
mkdir -p ~/.config/systemd/user/app-com.t3tools.T3Code-.scope.d
cat > ~/.config/systemd/user/app-com.t3tools.T3Code-.scope.d/50-oom-policy.conf <<'EOF'
# REA-Strong #23: when the kernel OOM-kills a process in T3 Code's scope, such as the Android emulator, systemd keeps the rest of T3 Code running.
[Scope]
OOMPolicy=continue
EOF
systemctl --user daemon-reload
systemctl --user show -p Id -p OOMPolicy 'app-com.t3tools.T3Code-*.scope'
```
- The last command prints `OOMPolicy=continue` for each loaded T3 Code scope. On 2026-12-05 the running scope took the drop-in at the `daemon-reload`, and `DropInPaths` listed the file. Each of these scopes started after that, and each had `OOMPolicy=continue` with the drop-in in `DropInPaths` (`systemctl --user show`):

  | Scope `app-com.t3tools.T3Code-<n>.scope` | Started (JST) | Checked |
  |---|---|---|
  | 1731384 | 2026-12-06 18:28:08 | 2026-12-06 20:04 (#23) |
  | 2458347 | 2026-12-09 13:48:51 | 2026-12-09, review of PR #34 |
  | 405579 | 2026-12-09 22:19:15 | 2026-12-09 22:43 (#30) |
  | 47261 | 2026-12-10 22:57:02 | 2026-12-10 23:54 |
  | 59279 | 2026-12-10 23:00:02 | 2026-12-10 23:54 |

  For 1731384, 47261 and 59279 the command printed these two lines, shown here with `<n>` for the scope's number and `~` for the home directory:
  ```
  OOMPolicy=continue
  DropInPaths=/run/user/1000/systemd/transient/app-com.t3tools.T3Code-<n>.scope.d/50-CPUWeight.conf /run/user/1000/systemd/transient/app-com.t3tools.T3Code-<n>.scope.d/50-IOWeight.conf ~/.config/systemd/user/app-com.t3tools.T3Code-.scope.d/50-oom-policy.conf
  ```
- A restart can split T3 Code across two scopes. At 23:54 JST on 2026-12-10 the main process (pid 59279) ran in `app-com.t3tools.T3Code-59279.scope`, and its zygote, GPU, network and renderer processes ran in `app-com.t3tools.T3Code-47261.scope`. #30 records a split after a restart on 2026-12-09.
- T3's `device_open` starts the emulator inside T3 Code's own scope. `/proc/<qemu pid>/cgroup` showed `app-com.t3tools.T3Code-405579.scope` at 22:48 JST on 2026-12-09 and `app-com.t3tools.T3Code-716427.scope` at 14:06 JST on 2026-12-10 (#9). The thread that holds the emulator issue checks the emulator's cgroup at its next start (`cat /proc/<qemu pid>/cgroup`).
- On 2026-12-09 (#9, `journalctl`) the emulator started at 22:48 JST with 4245 MB `available`, above the memory limit, and `available` fell to about 400 MB while it ran. At 23:26:56 systemd logged "The kernel OOM killer killed some processes in this unit" for `app-com.t3tools.T3Code-405579.scope`, which had `OOMPolicy=continue`, and the scope ended. The kernel's line `Out of memory: Killed process 540901 (qemu-system-x86)` is stamped 23:26:58. T3 Code started again in `app-com.t3tools.T3Code-716427.scope` at 23:27:58. The kernel log names only qemu and `systemd-coredump` as killed, and at 23:26:33 systemd-oomd had marked another program's scope, not T3 Code's. Why the rest of T3 Code's scope ended is not known.
- T3 Code runs each agent session in its own scope under `app-t3code-agents.slice`, outside T3 Code's own scope. One was `app.slice/app-t3code.slice/app-t3code-agents.slice/app-t3code-agents-c1be0dec6146.slice/t3code-claude-4ae7ead5.scope` (`/proc/<pid>/cgroup`). `docs/runs/2026-12-05-8.md` records `t3code-claude-*` scopes on 2026-12-05, and the first agent slice and scope in `journalctl --user` are stamped 09:00:22 JST on 2026-12-07. At 23:54 JST on 2026-12-10 the slice had `MemoryHigh=9446465536` (8.8 GiB) and `MemoryMax=11916687360` (11.1 GiB), from drop-ins under `/run/user/1000/systemd/user.control/` (`systemctl --user cat app-t3code-agents.slice`). On 2026-12-09 they read 9446526976 and 11916733440, and why they differ is not known.
- systemd-oomd also runs on mrid6. At 23:54 JST on 2026-12-10 `oomctl` listed 10 cgroups whose memory pressure it watches, each at 80% for 20 s: `/system.slice`, and these under `user@1000.service`: `app.slice`, `app-t3code.slice` inside it, `app-t3code-agents.slice` inside that, one slice inside that named `app-t3code-agents-c1be0dec6146.slice`, `background.slice`, `session.slice`, `user.slice`, and two `user-libpod_pod_<id>.slice` under `user.slice`. oomd sends SIGKILL to every process in the cgroup it picks (`man systemd-oomd`), so `OOMPolicy` does not protect T3 Code's scope from it. During #8's first boot it marked that scope for killing at 01:05:11, 01:05:35, 01:05:49 and 01:06:08 JST on 2026-12-05 (`journalctl -u systemd-oomd`). T3 Code kept running after each mark, and the journal did not say why. Those four entries have since left the journal, and #28 records their times. The owner chose to leave oomd and T3 Code's scope as they are (#28), because `ManagedOOMPreference=avoid` or `omit` in the drop-in would make oomd kill the owner's other programs first, which goes against the rule in "What agents may start" below. If oomd kills T3 Code's scope, a lead asks the owner again with that journal entry.

## REA install
- Registered with `claude mcp add --scope local`, run in the main checkout, at `rea-agents@7.0.0`. Local scope keeps it out of the owner's other projects and out of `@claude` on GitHub. It is registered for the main checkout's path, so REA analysts run there (core 3).
- REA's skill sits in the main checkout's `.claude/skills/reverse-engineer-anything/`, which `.gitignore` keeps out of the repo.
- REA's global `setup` command stays unused, because it writes to `~/.claude.json` and `~/.claude/skills/` for every project.
- The package is installed outside every repo, in `~/.local/share/rea-agents`, and the registration points at its `scripts/rea.mjs` with an absolute node path. `rea update` does not refresh a local registration. To move to another release, install it there, run `claude mcp remove --scope local rea` in the main checkout and add it again, then replace the skill copy: `rm -r .claude/skills/reverse-engineer-anything`, then the `cp -r` from the new release's `skills/` (last command below).
- `npm` ran the install script of `frida@17.23.2` and downloaded its binding: `~/.npm/_prebuilds/ada27f-frida-v17.23.2-napi-v8-linux-x64.tar.gz` is dated 2026-12-04 21:16:21, and `node_modules/rea-agents/node_modules/frida/build/frida_binding.node` exists. The "not yet covered by allowScripts" line in npm's output is a warning, and `npm config` shows `ignore-scripts = false`. REA imports `frida` in `dist/frida/FridaInstrumentationManager.js`, `dist/cli-runtime/fridaCommands-*.js` and `dist/mcp/createServer-*.js`. Phase a uses the adb operations. Whether any Frida operation works here was not tested.

Commands, run on 2026-12-04 (`CLAUDE_CONFIG_DIR` unset):
```sh
mise install node@24.22.3
export PATH=$HOME/.local/share/mise/installs/node/24.22.3/bin:$PATH
mkdir -p ~/.local/share/rea-agents && cd ~/.local/share/rea-agents
npm install --prefix . --no-audit --no-fund rea-agents@7.0.0

cd ~/.t3/projects/rea-strong   # the main checkout
claude mcp add --scope local rea -- \
  "$HOME/.local/share/mise/installs/node/24.22.3/bin/node" \
  "$HOME/.local/share/rea-agents/node_modules/rea-agents/scripts/rea.mjs" mcp
mkdir -p .claude/skills
cp -r ~/.local/share/rea-agents/node_modules/rea-agents/skills/reverse-engineer-anything .claude/skills/
```
Checks: `claude mcp list` in the main checkout shows `rea` as connected, `git status` there stays clean, `~/.claude.json` has no top-level `mcpServers.rea`, and `~/.claude/skills/` has no REA skill. In another directory, `claude mcp list` does not show `rea`.

## What agents may start
- The emulator: only the thread that holds the emulator issue, one emulator at a time, at or above the emulator memory limit (Android emulator). The thread that starts it closes it before it ends, so the slot opens again.
- Containers: only the Swift test container that `scripts/ci.sh` starts with `--rm`. Every other container belongs to the owner. When memory runs short, tell the owner instead of stopping someone else's program.
- The iPhone: the owner runs `scripts/phone-install.sh`. An agent runs it only when the owner asks in that thread.

## Paths
| Path | Holds |
|---|---|
| `~/.t3/projects/rea-strong` | the main checkout |
| `../rea-strong-wt/<branch>` | a worktree made by hand. `delegate_task` picks its own path |
| `~/rea-work/strong/<issue>/` | REA raw material, outside every repo |
| `~/Android/Sdk`, `~/.android/avd/` | the Android SDK and the AVD (above) |
| `~/.local/share/rea-agents` | the installed REA package |
| `~/.local/state/rea-strong/last-phone-install` | the last phone install: time, commit, run id |
| `.ci/` in each checkout | script output, ignored by git |

## Accounts and secrets
The owner signs in to each account, and agents use the session the owner left in each tool. The one exception is the Strong account, which an REA analyst creates in the emulator with Strong's Continue with Google and the throwaway Google account (#38).

| Account or secret | Kept in |
|---|---|
| GitHub `cnrrt` | `gh`'s entry in the system keyring |
| the signing Apple ID: free, and separate from the owner's main Apple ID | xtool's own store (`xtool auth login`) |
| the throwaway Google account | Google Play inside the emulator |
| the Strong account, made with Continue with Google and the throwaway Google account, never the owner's own | Strong inside the emulator |
| `CLAUDE_CODE_OAUTH_TOKEN`, made by `claude setup-token` | the repo's GitHub Actions secrets |

Their values never go into a tracked file, a log, a commit, an issue, a PR, a launch message or chat.
