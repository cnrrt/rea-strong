#!/usr/bin/env bash
# Checks that need no Mac: shell scripts, workflow files and the WorkoutCore package.
# The same command runs in a worktree, on main, and in the linux job of .github/workflows/ci.yml.
# A step whose tool is missing fails in CI (CI=true) and prints SKIPPED elsewhere, with an install hint.
# Each step writes its output to .ci/<step>.log; a failed step also prints the last 80 lines.
# The step() pattern comes from ai-interviewer's scripts/ci.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .ci

passed=()
skipped=()
total_start=$SECONDS

# step <name> <tool> <install hint> <command...>
step() {
  local name=$1 tool=$2 hint=$3 start=$SECONDS log=.ci/$1.log
  shift 3
  if ! command -v "$tool" >/dev/null; then
    if [[ ${CI:-} == true ]]; then
      printf '[ci] step %s FAILED: %s is not installed (%s)\n' "$name" "$tool" "$hint" >&2
      exit 1
    fi
    printf '[ci] step %s SKIPPED: %s is not installed (%s)\n' "$name" "$tool" "$hint"
    skipped+=("$name")
    return 0
  fi
  printf '[ci] step %s ...\n' "$name"
  if "$@" >"$log" 2>&1; then
    printf '[ci] step %s ok (%ss)\n' "$name" "$((SECONDS - start))"
    passed+=("$name")
  else
    tail -n 80 "$log" >&2
    printf '[ci] step %s FAILED (%ss), full log: %s\n' "$name" "$((SECONDS - start))" "$log" >&2
    exit 1
  fi
}

# WorkoutCore tests: the host's Swift when there is one (the linux job has Swift 6.4.3), otherwise
# the official image with the same Swift and Ubuntu release, run by podman (docs/decisions.md).
# The package is mounted read-only and the build output stays in the container.
SWIFT_IMAGE=docker.io/library/swift:6.4.3-noble
swift_test() {
  if command -v swift >/dev/null; then
    swift test --package-path Packages/WorkoutCore
  else
    podman run --rm --security-opt label=disable \
      --volume "$PWD/Packages/WorkoutCore:/pkg:ro" --workdir /pkg \
      "$SWIFT_IMAGE" swift test --scratch-path /tmp/build
  fi
}
swift_tool=swift
command -v swift >/dev/null || swift_tool=podman

step shellcheck shellcheck 'run mise install' shellcheck scripts/*.sh scripts/hooks/*
step actionlint actionlint 'run mise install' actionlint
step swift-test "$swift_tool" 'Fedora Workstation ships podman; or install Swift 6.4.3' swift_test

if ((${#skipped[@]} > 0)); then
  printf '[ci] ok: %s passed, %s SKIPPED (%s) in %ss. Only the GitHub checks run the skipped steps.\n' \
    "${#passed[@]}" "${#skipped[@]}" "${skipped[*]}" "$((SECONDS - total_start))"
else
  printf '[ci] ok: all %s steps passed in %ss\n' "${#passed[@]}" "$((SECONDS - total_start))"
fi
