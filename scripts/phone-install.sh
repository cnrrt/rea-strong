#!/usr/bin/env bash
# Installs the newest app build from main on the owner's iPhone over USB. xtool signs the
# unsigned IPA from CI with the free Apple ID kept for signing (docs/core/04-architecture.md).
# A free-account signature lasts 7 days, so run this at least once a week.
# Needs: gh signed in, xtool on PATH and signed in (`xtool auth login`), usbmuxd, and the iPhone
# on USB, unlocked, trusting this computer, with Developer Mode on.
# Writes "<time> <commit> <run id>" to ~/.local/state/rea-strong/last-phone-install, which
# dispatch runs read to remind the owner before the signature lapses.
set -euo pipefail
cd "$(dirname "$0")/.."

need() {
  command -v "$1" >/dev/null && return 0
  echo "[phone-install] $1 is not installed: $2" >&2
  exit 2
}
need gh 'https://cli.github.com'
need xtool 'see docs/core/06-machine.md'
need idevice_id 'sudo dnf install libimobiledevice-utils'

if [[ -z $(idevice_id -l 2>/dev/null) ]]; then
  echo "[phone-install] no iPhone found. Plug it in, unlock it, and tap Trust if it asks." >&2
  exit 3
fi

# Push and manual runs on main upload the IPA; pull request runs carry their own branch name.
latest=$(gh run list --workflow ci.yml --branch main --status success --limit 1 \
  --json databaseId,headSha --jq '.[] | "\(.databaseId) \(.headSha)"')
if [[ -z $latest ]]; then
  echo "[phone-install] main has no successful ci run yet" >&2
  exit 1
fi
run_id=${latest%% *}
sha=${latest#* }

dir=.ci/phone/$run_id
rm -rf "$dir"
if ! gh run download "$run_id" --name unsigned-ipa --dir "$dir"; then
  echo "[phone-install] run $run_id has no unsigned-ipa artifact; GitHub deletes it after 30 days." >&2
  echo "[phone-install] Build a new one with 'gh workflow run ci.yml --ref main', then run this again once it passes." >&2
  exit 1
fi
ipa=$(find "$dir" -name '*.ipa' -print -quit)
if [[ -z $ipa ]]; then
  echo "[phone-install] run $run_id has no IPA in its unsigned-ipa artifact" >&2
  exit 1
fi

echo "[phone-install] installing $(basename "$ipa") from commit ${sha:0:7} (run $run_id)"
xtool install "$ipa"

state=${XDG_STATE_HOME:-$HOME/.local/state}/rea-strong
mkdir -p "$state"
printf '%s %s %s\n' "$(date -Iseconds)" "$sha" "$run_id" >"$state/last-phone-install"
echo "[phone-install] ok. Run it again before $(date -d '+7 days' '+%Y-%m-%d %H:%M %Z')."
