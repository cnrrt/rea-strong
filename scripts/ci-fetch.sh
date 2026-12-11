#!/usr/bin/env bash
# Downloads the latest ci run of a branch (default: the current one) into .ci/remote/<run id>/.
# The ios-test artifact holds summary.json, xcodebuild.log and the UI-test screenshots under
# attachments/. When the run failed, failed.log holds the output of the failed steps.
# Exit status: 0 the run passed, 1 it failed, 3 it has not finished, 4 the download failed.
# Usage: scripts/ci-fetch.sh [branch]
set -euo pipefail
cd "$(dirname "$0")/.."

branch=${1:-$(git branch --show-current)}
if [[ -z $branch ]]; then
  echo "[ci-fetch] HEAD is detached; pass a branch name" >&2
  exit 2
fi

run=$(gh run list --workflow ci.yml --branch "$branch" --limit 1 \
  --json databaseId,status,conclusion,headSha,url \
  --jq '.[0] | select(.) | "\(.databaseId)|\(.status)|\(.conclusion // "")|\(.headSha)|\(.url)"')
if [[ -z $run ]]; then
  echo "[ci-fetch] no ci run for $branch yet. Is its pull request open?" >&2
  exit 1
fi
IFS='|' read -r id status conclusion sha url <<<"$run"
echo "[ci-fetch] run $id tested ${sha:0:7}: $status ${conclusion} $url"

local_sha=$(git rev-parse --verify --quiet "refs/heads/$branch" || true)
if [[ -n $local_sha && $local_sha != "$sha" ]]; then
  echo "[ci-fetch] warning: local $branch is at ${local_sha:0:7}, so this run is not for your latest commit"
fi
if [[ $status != completed ]]; then
  echo "[ci-fetch] the run is $status; fetch again after it completes"
  exit 3
fi

# Runs a command up to 3 times and prints the output of the try that succeeds. GitHub calls from
# mrid6 drop with EOF (issue #41).
retry() {
  local try out
  for try in 1 2 3; do
    if out=$("$@"); then
      [[ -z $out ]] || printf '%s\n' "$out"
      return 0
    fi
    echo "[ci-fetch] try $try of 3 failed" >&2
  done
  return 1
}

# gh does not extract over files that exist, so each try starts from an empty directory.
download() {
  rm -rf "$dir" && mkdir -p "$dir" && gh run download "$id" --dir "$dir"
}

download_failed() {
  echo "[ci-fetch] the download of run $id failed" >&2
  exit 4
}

dir=.ci/remote/$id
rm -rf "$dir"
mkdir -p "$dir"
# The artifact list tells a run with nothing to download from a download that failed.
count=$(retry gh api "repos/{owner}/{repo}/actions/runs/$id/artifacts" \
  --jq '[.artifacts[] | select(.expired | not)] | length') || download_failed
if [[ $count == 0 ]]; then
  echo "[ci-fetch] run $id has no artifacts"
else
  retry download || download_failed
fi
if [[ $conclusion != success ]]; then
  gh run view "$id" --log-failed >"$dir/failed.log" 2>&1 || true
  echo "[ci-fetch] output of failed steps: $dir/failed.log"
fi
find "$dir" -name '*.png' | sort | sed 's/^/[ci-fetch] screenshot: /'
[[ $conclusion == success ]]
