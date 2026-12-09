#!/usr/bin/env bash
#
# The owner's one-time setup, in seven stages (issue #4, run by the owner in #5): a free Apple ID
# for signing, xtool 1.24.0, xtool's sign-in, the iPhone on USB, Developer Mode, the first phone
# install, and the CLAUDE_CODE_OAUTH_TOKEN secret for @claude. Each stage checks its result before
# the next one starts, and a rerun skips the stages already done.
# No password or token passes through this script: xtool and gh prompt for them themselves, and
# `claude setup-token` prints its token straight to the terminal. Only the Apple ID is the owner's
# word, because no program can see it. The wizard remembers it as "apple-id" in
# ~/.local/state/rea-strong/owner-setup, which holds step names and no secrets. Delete that file to
# be asked again. The USB and Developer Mode stages are skipped once the first phone install is on
# record (~/.local/state/rea-strong/last-phone-install, written by scripts/phone-install.sh), so
# stage 7 does not need the phone.
# Written with the /wizard skill. The block from "Wizard library" to "STAGES" is its library.

# SC2329: the wizard library has helpers this wizard does not use, and retry_until calls functions by name.
# SC1087: the library's `$e[Enter keeps current]` expands $e on purpose, followed by a literal bracket.
# shellcheck disable=SC2329,SC1087
set -euo pipefail

# ──────────────────────────────────────────────────────────────────────────
# Wizard library: delightful, consistent UX, identical across every wizard.
# ──────────────────────────────────────────────────────────────────────────

if [[ -t 1 ]] && command -v tput >/dev/null 2>&1 && [[ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]]; then
  BOLD=$(tput bold); DIM=$(tput dim); RESET=$(tput sgr0)
  BLUE=$(tput setaf 4); GREEN=$(tput setaf 2); YELLOW=$(tput setaf 3)
else
  BOLD=""; DIM=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""
fi

# Author sets this at the top of the stages section.
TOTAL_STAGES=0

_STAGE_INDEX=0
ENV_FILE="${ENV_FILE:-.env}"
WRITTEN_ENV=()    # KEYs written to ENV_FILE this run
WRITTEN_SECRET=() # secret NAMEs set this run
SKIPPED=()        # things we couldn't do (e.g. gh missing)

# _clear wipes the terminal so only the current step is on screen. No-op when
# output isn't a terminal, so piped logs stay readable.
_clear() {
  [[ -t 1 ]] || return 0
  if command -v tput >/dev/null 2>&1 && tput clear 2>/dev/null; then return 0; fi
  printf '\033[2J\033[3J\033[H'
}

# banner "Title" shows the opening frame: what this wizard does.
banner() {
  _clear
  printf '\n%s%s  %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
  printf '%s  %s stages%s\n\n' "$DIM" "$TOTAL_STAGES" "$RESET"
  printf '%s  You drive the browser; this wizard tells you exactly what to do and\n' "$DIM"
  printf '  captures the values you copy back. Stop any time with Ctrl-C and re-run\n'
  printf '  later, since it remembers values already saved.%s\n' "$RESET"
  pause "Ready to start?"
}

# stage "Name" clears the screen, then announces a stage and shows progress.
# Clearing keeps only the current step on screen.
stage() {
  _clear
  _STAGE_INDEX=$((_STAGE_INDEX + 1))
  printf '\n%s%s▸ Stage %s/%s · %s%s\n' \
    "$BOLD" "$BLUE" "$_STAGE_INDEX" "$TOTAL_STAGES" "$1" "$RESET"
}

# say "..." prints a plain instruction line.
say()  { printf '  %s\n' "$1"; }
# step "..." is a numbered-feeling action the human takes in the browser.
step() { printf '  %s•%s %s\n' "$BLUE" "$RESET" "$1"; }
note() { printf '  %s%s%s\n' "$DIM" "$1" "$RESET"; }
warn() { printf '  %s⚠ %s%s\n' "$YELLOW" "$1" "$RESET"; }

# open_url URL opens it in the human's browser, cross-platform incl. WSL.
open_url() {
  local url="$1"
  printf '  %s↗ opening%s %s\n' "$GREEN" "$RESET" "$url"
  { if   command -v wslview     >/dev/null 2>&1; then wslview "$url"
    elif command -v explorer.exe >/dev/null 2>&1; then explorer.exe "$url"
    elif command -v xdg-open    >/dev/null 2>&1; then xdg-open "$url"
    elif command -v open        >/dev/null 2>&1; then open "$url"
    else false; fi
  } >/dev/null 2>&1 || warn "couldn't open a browser, so visit it manually: $url"
}

# pause "msg" waits for the human to confirm they've done the manual part.
pause() {
  printf '  %s%s%s ' "$DIM" "${1:-Press Enter to continue}" "$RESET"
  read -r _ || true
}

# confirm "question" is a y/N gate; returns success on yes.
confirm() {
  local reply=""
  printf '  %s? %s [y/N] ' "$YELLOW" "$1"
  read -r reply || true
  [[ "$reply" =~ ^[Yy] ]]
}

# _existing KEY: current value of KEY in ENV_FILE, if any, with write_env's single
# quotes or a plain dotenv double-quoted value undone.
_existing() {
  [[ -f "$ENV_FILE" ]] || return 1
  local line value sq="'\\''"; line=$(grep -E "^${1}=" "$ENV_FILE" | tail -n1) || return 1
  value="${line#*=}"
  if [[ "$value" == \'*\' ]]; then value="${value:1:${#value}-2}"; value="${value//"$sq"/\'}"
  elif [[ "$value" == \"*\" ]]; then
    value="${value:1:${#value}-2}"
    [[ "$value" == *[\\\$\"]* ]] && return 1   # escapes, $ or ": can't decode safely; ask again
  fi
  printf '%s' "$value"
}

# ask KEY "Prompt" reads a value into $KEY. Offers the existing .env value as
# a default on re-runs (Enter keeps it). Visible input (non-secret), edited
# with Readline. Fails at EOF with no input.
ask() {
  local key="$1" prompt="$2" current input s=$'\001' e=$'\002' p rc=0
  current=$(_existing "$key" || true)
  # Readline needs the colour codes wrapped in \001..\002 to place the cursor.
  p="  $s$BOLD$e$prompt$s$RESET$e "
  [[ -n "$current" ]] && p+="$s$DIM$e[Enter keeps current]$s$RESET$e "
  read -e -r -p "$p" input || rc=1
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# ask_secret KEY "Prompt" is like ask, but input is hidden.
ask_secret() {
  local key="$1" prompt="$2" current input rc=0
  current=$(_existing "$key" || true)
  if [[ -n "$current" ]]; then
    printf '  %s%s%s %s[Enter keeps current]%s ' "$BOLD" "$prompt" "$RESET" "$DIM" "$RESET"
  else
    printf '  %s%s%s ' "$BOLD" "$prompt" "$RESET"
  fi
  read -rs input || rc=1
  printf '\n'
  if (( rc )) && [[ -z "$input" ]]; then return 1; fi
  [[ -z "$input" && -n "$current" ]] && input="$current"
  printf -v "$key" '%s' "$input"
}

# write_env KEY VALUE upserts KEY='VALUE' into ENV_FILE (replaces any existing
# line) and sets $KEY. Idempotent. Creates ENV_FILE at mode 0600; writes through
# a symlink and keeps an existing file's mode.
write_env() {
  local key="$1" value="$2" tmp sq="'\\''"
  [[ -e "$ENV_FILE" ]] || (umask 077 && : > "$ENV_FILE")
  tmp=$(mktemp)
  grep -vE "^${key}=" "$ENV_FILE" > "$tmp" || true
  printf "%s='%s'\n" "$key" "${value//\'/$sq}" >> "$tmp"
  cat "$tmp" > "$ENV_FILE"
  rm -f "$tmp"
  printf -v "$key" '%s' "$value"
  WRITTEN_ENV+=("$key")
  printf '  %s✓ wrote%s %s → %s\n' "$GREEN" "$RESET" "$key" "$ENV_FILE"
}

# set_secret NAME VALUE sets a GitHub Actions repo secret via gh. Falls back
# to a warning (and records it) if gh is unavailable or unauthenticated.
set_secret() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if printf '%s' "$value" | gh secret set "$name" >/dev/null 2>&1; then
      WRITTEN_SECRET+=("$name")
      printf '  %s✓ set%s GitHub secret %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub secret $name (set it manually: gh secret set $name)")
  warn "skipped GitHub secret $name: gh not ready; set it later"
}

# set_var NAME VALUE sets a GitHub Actions repo variable (non-secret).
set_var() {
  local name="$1" value="$2"
  if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    if gh variable set "$name" --body "$value" >/dev/null 2>&1; then
      printf '  %s✓ set%s GitHub variable %s\n' "$GREEN" "$RESET" "$name"
      return
    fi
  fi
  SKIPPED+=("GitHub variable $name")
  warn "skipped GitHub variable $name, gh not ready; set it later"
}

# finish clears, then shows a closing summary of everything configured.
finish() {
  _clear
  printf '\n%s%s  ✓ Setup complete%s\n' "$BOLD" "$GREEN" "$RESET"
  (( ${#WRITTEN_ENV[@]} ))    && note "wrote ${#WRITTEN_ENV[@]} value(s) to $ENV_FILE: ${WRITTEN_ENV[*]}"
  (( ${#WRITTEN_SECRET[@]} )) && note "set ${#WRITTEN_SECRET[@]} GitHub secret(s): ${WRITTEN_SECRET[*]}"
  if (( ${#SKIPPED[@]} )); then
    printf '\n'; warn "still to do by hand:"
    for s in "${SKIPPED[@]}"; do note "  - $s"; done
  fi
  printf '\n'
}

# ──────────────────────────────────────────────────────────────────────────
# STAGES: one stage() per step the human takes.
# Keep every stage inside run_wizard and the last line as is: bash then parses
# the whole file before the first prompt, so an edit mid-run can't break it.
# ──────────────────────────────────────────────────────────────────────────

REPO=cnrrt/rea-strong
XTOOL_VERSION=1.24.0
# SHA-256 of xtool-x86_64.AppImage in the 1.24.0 release, from the release's own asset digest.
XTOOL_SHA256=dbfd9d7216f077c84c171b688c4173c37c23ca76bf7fd185d1a9ae8a53dab59f
XTOOL_URL=https://github.com/xtool-org/xtool/releases/download/$XTOOL_VERSION/xtool-x86_64.AppImage
XTOOL_BIN=$HOME/.local/bin/xtool
SECRET_NAME=CLAUDE_CODE_OAUTH_TOKEN
STATE_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/rea-strong
DONE_FILE=$STATE_DIR/owner-setup
PATH_ADDED=0
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)

# Marks for steps only the owner can vouch for. The file holds step names, never values.
is_done() { [[ -f $DONE_FILE ]] && grep -qxF "$1" "$DONE_FILE"; }
mark_done() { mkdir -p "$STATE_DIR" && printf '%s\n' "$1" >>"$DONE_FILE"; }

# already "why" tells the owner a stage is finished and moves on after a moment.
already() {
  printf '  %s✓ already done:%s %s\n' "$GREEN" "$RESET" "$1"
  [[ -t 1 ]] && sleep 1
  return 0
}

# retry_until "success text" "failure text" command... runs the command until it succeeds. When it
# fails, the owner can fix the problem and try again, or stop. A rerun picks up at this stage.
retry_until() {
  local ok=$1 failure=$2
  shift 2
  until "$@"; do
    warn "$failure"
    confirm "Fixed it? Check again" || { printf '\n  Stopped. Run this wizard again to continue here.\n\n'; exit 1; }
  done
  printf '  %s✓ checked:%s %s\n' "$GREEN" "$RESET" "$ok"
}

xtool_installed() {
  [[ -x $XTOOL_BIN ]] && [[ $("$XTOOL_BIN" --version 2>/dev/null) == "xtool $XTOOL_VERSION" ]]
}
# get_xtool installs the pinned AppImage, then checks that it reports the pinned version.
get_xtool() { install_xtool && xtool_installed; }
# log_in_xtool runs xtool's own login prompts, then checks the result.
log_in_xtool() { "$XTOOL_BIN" auth login && xtool_logged_in; }
xtool_logged_in() {
  [[ -x $XTOOL_BIN ]] && [[ $("$XTOOL_BIN" auth status 2>/dev/null | head -n1) == "Logged in." ]]
}
# first_phone prints the UDID of the first listed iPhone.
first_phone() { idevice_id -l 2>/dev/null | head -n1; }
# phone_trusted is true once that iPhone trusts this computer. usbmuxd lists a phone that is still
# waiting for the Trust tap, so being listed is not enough.
phone_trusted() {
  local udid
  udid=$(first_phone)
  [[ -n $udid ]] && idevicepair --udid "$udid" validate >/dev/null 2>&1
}
# developer_mode_on asks the first listed phone for its Developer Mode status. idevicedevmodectl
# prints "enabled" or "disabled" after the UDID, and "N/A" where the setting does not exist.
developer_mode_on() {
  local udid
  udid=$(first_phone)
  [[ -n $udid ]] && idevicedevmodectl --udid "$udid" list 2>/dev/null | grep -Eq '(^|[[:space:]])enabled[[:space:]]*$'
}
# check_developer_mode is stage 5's check. While Developer Mode is not enabled, each call asks the
# phone to show the setting again, so a reveal that failed once gets another try.
check_developer_mode() {
  local udid
  developer_mode_on && return 0
  udid=$(first_phone)
  [[ -n $udid ]] && idevicedevmodectl --udid "$udid" reveal
  return 1
}
# first_install_done is true once scripts/phone-install.sh has finished once.
first_install_done() { [[ -s $STATE_DIR/last-phone-install ]]; }
secret_set() {
  gh secret list --repo "$REPO" --json name --jq '.[].name' 2>/dev/null | grep -qxF "$SECRET_NAME"
}

# Downloads the pinned AppImage, checks its SHA-256, and moves it into place only if it matches.
install_xtool() {
  local tmp
  if [[ $(uname -m) != x86_64 ]]; then
    warn "this wizard pins the x86_64 AppImage, and this machine is $(uname -m)"
    return 1
  fi
  mkdir -p "$(dirname "$XTOOL_BIN")"
  tmp=$(mktemp "$XTOOL_BIN.XXXXXX")
  if ! curl -fL --retry 3 -sS -o "$tmp" "$XTOOL_URL"; then
    rm -f "$tmp"
    warn "the download failed"
    return 1
  fi
  if [[ $(sha256sum "$tmp" | cut -d' ' -f1) != "$XTOOL_SHA256" ]]; then
    rm -f "$tmp"
    warn "the download does not match the pinned SHA-256, so it was thrown away"
    return 1
  fi
  chmod +x "$tmp"
  mv -f "$tmp" "$XTOOL_BIN"
}

preflight() {
  local missing=0 tool hint
  for pair in \
    'gh|https://cli.github.com, then run: gh auth login' \
    'curl|sudo dnf install curl' \
    'sha256sum|sudo dnf install coreutils' \
    'idevice_id|sudo dnf install libimobiledevice-utils' \
    'idevicepair|sudo dnf install libimobiledevice-utils' \
    'idevicedevmodectl|sudo dnf install libimobiledevice-utils' \
    'claude|https://code.claude.com/docs'; do
    tool=${pair%%|*}
    hint=${pair#*|}
    command -v "$tool" >/dev/null || { warn "$tool is not installed: $hint"; missing=1; }
  done
  if command -v gh >/dev/null && ! gh auth status >/dev/null 2>&1; then
    warn "gh is not signed in. Run: gh auth login"
    missing=1
  fi
  if ((missing)); then
    printf '\n  Fix the lines above, then run this wizard again.\n\n'
    exit 1
  fi
  case ":$PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) PATH=$HOME/.local/bin:$PATH; PATH_ADDED=1 ;;
  esac
}

run_wizard() {

TOTAL_STAGES=7

preflight
banner "REA-Strong: owner setup"

# ── 1. Apple ID ──────────────────────────────────────────────────────────
stage "A free Apple ID, used only for signing"
if xtool_logged_in || is_done apple-id; then
  already "the signing Apple ID exists"
else
  say "The app is signed with a free Apple ID that is separate from your main one."
  say "xtool's password login uses private Apple APIs, so keep your main ID out of it."
  open_url "https://account.apple.com/account"
  step "Choose Create Your Apple Account, and use a new email address."
  step "Finish the email and phone verification Apple asks for."
  step "Leave Advanced Data Protection off for this ID. xtool issue 407 reports that with it on, the 2FA code may never arrive."
  note "This wizard cannot see your Apple account, so the next question is your word. Stage 3 proves the ID works."
  confirm "Is the new Apple ID created and verified?" || { printf '\n  Stopped. Run this wizard again once the Apple ID exists.\n\n'; exit 1; }
  mark_done apple-id
fi

# ── 2. xtool ─────────────────────────────────────────────────────────────
stage "Install xtool $XTOOL_VERSION as ~/.local/bin/xtool"
if xtool_installed; then
  already "$XTOOL_BIN reports xtool $XTOOL_VERSION"
else
  say "Downloading the $XTOOL_VERSION AppImage and checking it against its published SHA-256."
  if [[ -e $XTOOL_BIN ]]; then
    warn "$XTOOL_BIN exists and is not $XTOOL_VERSION. It will be replaced."
    confirm "Replace it?" || { printf '\n  Stopped. Move it away and run this wizard again.\n\n'; exit 1; }
  fi
  retry_until "xtool $XTOOL_VERSION is installed" \
    "xtool $XTOOL_VERSION is not installed yet (AppImages need FUSE: sudo dnf install fuse-libs)" get_xtool
fi
if ((PATH_ADDED)); then
  warn "$HOME/.local/bin is not on your PATH. The wizard added it for this run; add it to your shell's PATH before running scripts/phone-install.sh by hand."
  pause "Press Enter when you have read this"
fi

# ── 3. xtool sign-in ─────────────────────────────────────────────────────
stage "Sign xtool in with the Apple ID"
if xtool_logged_in; then
  already "xtool auth status says Logged in"
else
  say "xtool will ask for a login mode, your Apple ID, its password and a 2FA code."
  say "Choose 1 (Password). xtool's password prompt hides what you type, and its 2FA prompt shows the code."
  say "If it asks you to select a team, pick the one it lists for this Apple ID."
  retry_until "xtool auth status says Logged in" "xtool is not logged in yet" log_in_xtool
fi

# ── 4. iPhone on USB ─────────────────────────────────────────────────────
stage "Plug in the iPhone and trust this computer"
if first_install_done; then
  already "the first install is on record, so the phone is not needed now"
elif phone_trusted; then
  already "idevicepair validate accepts $(first_phone)"
else
  step "Plug the iPhone into this computer with a USB cable and unlock it."
  step "Tap Trust on the phone when it asks, and enter the passcode."
  retry_until "idevicepair validate accepts the iPhone" \
    "The iPhone does not trust this computer yet, or is not connected. Unlock the phone and tap Trust. With no Trust prompt, replug it or try another cable or port" phone_trusted
fi

# ── 5. Developer Mode ────────────────────────────────────────────────────
stage "Turn on Developer Mode on the iPhone"
if first_install_done; then
  already "the first install is on record, so Developer Mode was on"
elif developer_mode_on; then
  already "idevicedevmodectl reports Developer Mode enabled"
else
  say "The Developer Mode row may be missing from Settings. Each check asks the phone to show it."
  step "On the iPhone, open Settings > Privacy & Security, scroll to the bottom, tap Developer Mode."
  step "Switch it on, tap Restart, and after the restart tap Turn On and enter the passcode."
  note "The phone locks and may drop off USB while it restarts. Unlock it and wait for it to be listed again."
  retry_until "idevicedevmodectl reports Developer Mode enabled" \
    "Developer Mode is not enabled yet, or the phone is not connected. Unlock it and plug it in" check_developer_mode
fi

# ── 6. First phone install ───────────────────────────────────────────────
stage "Install the app on the iPhone"
if first_install_done; then
  already "the last install is on record: $(cut -d' ' -f1,2 "$STATE_DIR/last-phone-install")"
else
  say "Running scripts/phone-install.sh. It needs a green CI run on main with an IPA artifact."
  say "Keep the phone unlocked and plugged in until it finishes."
  retry_until "scripts/phone-install.sh finished" \
    "scripts/phone-install.sh did not finish. Read its message above" "$ROOT/scripts/phone-install.sh"
  printf '\n'
  say "If iOS says Untrusted Developer when you open the app, trust your Apple ID on the phone:"
  step "Settings > General > VPN & Device Management > your Apple ID's email > Trust."
  pause "Press Enter when you have read this"
fi

# ── 7. @claude token ─────────────────────────────────────────────────────
stage "Give GitHub Actions a Claude token for @claude"
if secret_set; then
  already "$SECRET_NAME is already a secret of $REPO"
else
  say "This lets @claude run on your Claude subscription. Two commands, in order."
  step "First, claude setup-token opens a browser sign-in and prints a token."
  step "Copy the token. Second, gh secret set asks for it with hidden input."
  confirm "Run claude setup-token now?" || { printf '\n  Stopped. Run this wizard again to continue here.\n\n'; exit 1; }
  claude setup-token || warn "claude setup-token exited with an error. Check its message above."
  printf '\n'
  say "Now paste the token at the gh prompt. It is not echoed, logged or saved."
  until secret_set; do
    gh secret set "$SECRET_NAME" --repo "$REPO" || true
    secret_set && break
    warn "$SECRET_NAME is not in the secrets of $REPO yet"
    confirm "Try the gh prompt again?" || { printf '\n  Stopped. Run this wizard again to continue here.\n\n'; exit 1; }
  done
  printf '  %s✓ checked:%s %s is a secret of %s\n' "$GREEN" "$RESET" "$SECRET_NAME" "$REPO"
  # The token was on screen after claude setup-token. Clear scrollback too, where the terminal allows it.
  [[ -t 1 ]] && printf '\033[2J\033[3J\033[H'
fi

finish
}

run_wizard "$@"; exit
