#!/usr/bin/env bash
# macOS only. Archives a Release build without code signing and packs it as
# .ci/ios-ipa/<name>-unsigned.ipa. scripts/phone-install.sh signs it with xtool and installs it
# on the owner's iPhone (docs/core/04-architecture.md). The ios job in .github/workflows/ci.yml
# runs it on pushes and manual runs, not on pull requests.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $(uname -s) != Darwin ]]; then
  echo "ios-ipa.sh needs macOS with Xcode." >&2
  exit 2
fi

name=$(sed -n 's/^name: *//p' project.yml)
out=.ci/ios-ipa
rm -rf "$out"
mkdir -p "$out"

pretty() { if command -v xcbeautify >/dev/null; then xcbeautify; else cat; fi; }

if ! command -v xcodegen >/dev/null; then
  HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 brew install xcodegen
fi
xcodegen generate --spec project.yml --quiet

xcodebuild archive \
  -project "$name.xcodeproj" \
  -scheme "$name" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$out/$name.xcarchive" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" 2>&1 | tee "$out/archive.log" | pretty

app="$out/$name.xcarchive/Products/Applications/$name.app"
if [[ ! -d $app ]]; then
  echo "[ios-ipa] the archive has no $app" >&2
  exit 1
fi
mkdir "$out/Payload"
cp -R "$app" "$out/Payload/"
(cd "$out" && zip -qry "$name-unsigned.ipa" Payload)
rm -rf "$out/Payload"
echo "[ios-ipa] $(du -h "$out/$name-unsigned.ipa" | cut -f1) $out/$name-unsigned.ipa"
