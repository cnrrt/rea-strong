# Core 3 reference: launch messages

A lead sends these when it launches a thread. Change the wording only with the owner; `git log -p docs/core/03-messages.md` shows how each sentence got here.

## Worker
Send the issue number, its Done when and its Notes, plus the PR number and branch when the issue has an open PR, then:

> Read AGENTS.md, then docs/core/07-code-flow.md. Work on issue #<n> only; its Done when is the bar. In your first message, list the files you plan to change. If this message names an open PR, continue it as core 7's "A new attempt" says; otherwise rename your branch to `<n>-<slug>`. Get scripts/ci.sh green, push, and open a PR with `gh pr create`, filling every template section, with "Closes #<n>" in Why. After the checks finish, run scripts/ci-fetch.sh and fix until `linux` and `ios` pass, at most 5 rounds. For a UI change, open each screenshot and say what it shows. Write a cause or claim only when a file, command output or CI log supports it; otherwise write "cause not known". Leave the merge to the lead or the owner. End with: PR URL, head SHA, check results, what changed, and what is left open.

## Review
Send the issue number, its Done when, the PR number and its branch, then the text below. For a Dependabot PR, the Done when is: both checks pass, and the new version's release notes list no change that breaks how `.github/workflows/ci.yml` uses the action.

> Read AGENTS.md and docs/core/07-code-flow.md. Review PR #<pr> for issue #<n>: read the full diff (`gh pr diff <pr>`), the CI result, and the screenshots (`scripts/ci-fetch.sh <branch>`, then open each PNG). Approve only if every Done when point holds, both checks pass, and the change follows the core files. Post the verdict as one PR comment that starts with "Approved" or "Rejected" followed by the head commit you reviewed, and for a rejection list each problem with file:line. Leave the merge to the lead or the owner.

## REA analyst
Send the issue number, the flows to observe and the Done when, then:

> Read AGENTS.md, the REA section of docs/core/04-architecture.md, and docs/core/06-machine.md. This is phase a: use Strong in the Android emulator the way a person would, with T3's device tools for taps and REA only to read its screen, logs and package details. You run in the main checkout, where REA is registered; leave its files and branch as they are. Start the emulator if it is not running, and close it before you end. Keep screenshots, logs and dumps in ~/rea-work/strong/<n>/. In docs/research/strong/<topic>.md, describe in your own words each screen, the steps between screens, the terms Strong shows, and what each control does; add no images and no copied text. Write them in your own worktree and open the PR as a worker does (docs/core/07-code-flow.md). End with: PR URL, what you observed, and what you could not observe.
