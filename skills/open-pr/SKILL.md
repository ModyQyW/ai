---
name: open-pr
description: Use when the user seeks to open a GitHub pull request from the current branch, to the default branch, a test branch or both. For existing PRs and other GitHub tasks, use gh.
compatibility: Requires git, bash and the GitHub CLI (gh) logged in to the configured account.
---

Open PRs from the current branch that a reviewer can understand from the title and body alone. The user asking for a PR is the go-ahead to push and create it; preview with `--dry-run` only when the target or reviewer is in doubt.

## Driver

Run `scripts/create-pr.sh`, next to this file, by its absolute path from the target repo. It pushes the branch, opens the PRs as the configured account, and sets the label and reviewer.

```bash
create-pr.sh --desc "feat: add plan selector" --body-file <path>   # all configured targets
create-pr.sh prod ...                          # default branch only
create-pr.sh test ...                          # newest test branch only
create-pr.sh test --base test/cycle-114 ...    # specific base; also works with prod
```

- `--reviewer <login>` overrides the reviewer of the default-branch PR, otherwise picked from recent authors of the changed files. Test PRs get no reviewer.
- `--no-issue` stops the driver from reading a branch such as `fix/utf-8-decode` as Linear issue `UTF-8`.

## Settings

The driver reads four git config keys; repo-local values override `--global`. On `CONFIG-NEEDED <keys>`, ask the user for all missing values at once, and whether each applies globally or to this repo. An empty value means "none".

| Key | Meaning | Example |
| --- | --- | --- |
| `open-pr.githubUser` | Login that opens the PRs; cannot be empty | `octocat` |
| `open-pr.titlePrefix` | Text before every title; accepts `{base}`, `{target}` (`test`, or the base for a prod PR), `{branch}`, `{issue}` | `[{target}] [{branch}]` |
| `open-pr.testBranch` | Glob of test branches; the highest version gets a PR | `test/cycle-*` |
| `open-pr.prodLabel` | Label for the default-branch PR | `ready-to-release` |

## Title and body

- Base both on the branch's full diff and commits, plus the Linear issue named in the branch when there is one (`linear-cli` skill, if installed).
- `--desc` is one English conventional-commit subject covering the whole PR, without the prefix or issue key.
- Write the body to a uniquely named file outside the repo: the driver rejects a dirty working tree.
- Match the language of the repo's recently merged PRs, including bilingual bodies.
- Use the sections `What changed`, `Why` and `Tradeoffs`. Cover every meaningful change, the problem it solves, and what was given up or remains risky. Use plain words and put completeness before brevity.
- With a Linear issue, start the body with `Fixes ENG-123` when merging completes the issue, or `Part of ENG-123` when it doesn't.

## Constraints

- Never guess a setting or a reviewer. On `REVIEWER-NEEDED <url>`, ask the user, then assign their choice.
- Never force-push to get past a rejected push; report git's error.
- After a timeout or network error, check whether the PR exists before running the driver again.

## Done

Every requested PR is open. Report each one's URL, base, title and reviewer from the driver's full output, and any target that failed with the reason; a failed test PR does not stop the default-branch PR.
