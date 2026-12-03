#!/usr/bin/env bash
# macOS only. Generates the Xcode project from project.yml, runs the WorkoutCore tests on the Mac,
# then builds the app and runs the UI tests on the newest available iPhone simulator.
# Output in .ci/ios-test/: swift-test.log, xcodebuild.log, Tests.xcresult, summary.json, and
# attachments/ with the screenshots the UI tests keep. The ios job in .github/workflows/ci.yml
# runs this script and uploads that directory as the ios-test artifact.
# IOS_SIMULATOR_NAME (for example "iPhone 17") overrides the simulator choice.
set -euo pipefail
cd "$(dirname "$0")/.."

if [[ $(uname -s) != Darwin ]]; then
  echo "ios-test.sh needs macOS with Xcode. On Linux, run scripts/ci.sh and read the ios CI job." >&2
  exit 2
fi

name=$(sed -n 's/^name: *//p' project.yml)
out=.ci/ios-test
rm -rf "$out"
mkdir -p "$out"

pretty() { if command -v xcbeautify >/dev/null; then xcbeautify; else cat; fi; }

if ! command -v xcodegen >/dev/null; then
  echo "[ios-test] installing xcodegen with Homebrew"
  HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_INSTALL_CLEANUP=1 brew install xcodegen
fi
echo "[ios-test] $(xcodebuild -version | tr '\n' ' ')"
echo "[ios-test] xcodegen $(xcodegen --version)"
xcodegen generate --spec project.yml --quiet

echo "[ios-test] swift test (WorkoutCore on macOS)"
swift test --package-path Packages/WorkoutCore 2>&1 | tee "$out/swift-test.log"

# Only iOS runtimes no newer than the selected Xcode's simulator SDK: the runner image also holds
# runtimes for a newer Xcode. Among those, the newest runtime that has IOS_SIMULATOR_NAME, then
# "iPhone 17"; failing both, the newest runtime's first iPhone.
# The Python below uses only double quotes because bash passes it in single quotes.
sdk=$(xcrun --sdk iphonesimulator --show-sdk-version)
echo "[ios-test] iOS simulator SDK $sdk"
udid=$(xcrun simctl list --json devices available | SDK_VERSION=$sdk python3 -c '
import json, os, sys
want = [n for n in (os.environ.get("IOS_SIMULATOR_NAME"), "iPhone 17") if n]
sdk = tuple(int(p) for p in os.environ["SDK_VERSION"].split(".") if p.isdigit())[:2]
runtimes = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    marker = "SimRuntime.iOS-"
    if marker not in runtime:
        continue
    version = tuple(int(p) for p in runtime.split(marker, 1)[1].split("-") if p.isdigit())
    phones = [d for d in devices if d.get("isAvailable") and d["name"].startswith("iPhone")]
    if phones and version[:2] <= sdk:
        runtimes.append((version, phones))
runtimes.sort(key=lambda r: r[0], reverse=True)
chosen = next(((v, d) for n in want for v, phones in runtimes for d in phones if d["name"] == n), None)
if chosen is None and runtimes:
    chosen = (runtimes[0][0], runtimes[0][1][0])
if chosen:
    version, device = chosen
    label = device["name"] + " on iOS " + ".".join(str(p) for p in version)
    print("[ios-test] simulator: " + label, file=sys.stderr)
    print(device["udid"])
')
if [[ -z $udid ]]; then
  echo "[ios-test] no available iPhone simulator" >&2
  exit 1
fi

status=0
xcodebuild test \
  -project "$name.xcodeproj" \
  -scheme "$name" \
  -destination "id=$udid" \
  -resultBundlePath "$out/Tests.xcresult" \
  CODE_SIGNING_ALLOWED=NO 2>&1 | tee "$out/xcodebuild.log" | pretty || status=$?

# These two need Xcode 16 or later. A failure here leaves the test result unchanged.
xcrun xcresulttool get test-results summary --path "$out/Tests.xcresult" >"$out/summary.json" \
  || echo "[ios-test] warning: could not write summary.json" >&2
xcrun xcresulttool export attachments --path "$out/Tests.xcresult" --output-path "$out/attachments" \
  || echo "[ios-test] warning: could not export attachments" >&2

if ((status != 0)); then
  echo "[ios-test] xcodebuild test FAILED (exit $status), full log: $out/xcodebuild.log" >&2
  exit "$status"
fi
echo "[ios-test] ok"
