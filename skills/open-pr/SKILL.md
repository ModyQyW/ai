---
name: open-pr
description: Push the current branch and open its GitHub PRs — to the default branch and, when the repo has test branches, the newest one — with title, body, reviewer and Linear link. Use to create or open a PR, PR to main or test, 提 PR, or /open-pr.
compatibility: Requires git, bash and the GitHub CLI (gh) logged in to the configured account.
---

# open-pr

Run `scripts/create-pr.sh`, which sits next to this file, from the repo by
its absolute path (a global install usually puts it at
`~/.agents/skills/open-pr/scripts/create-pr.sh`). It pushes and opens the PRs;
`--dry-run` only prints the plan. The user asking for a PR is the go-ahead —
dry-run first only when the target or reviewer is in doubt.

## Settings

Four git config keys; repo-local overrides `--global`. If any was never set,
the driver prints `CONFIG-NEEDED <keys>` and exits 3: ask the user for all
missing ones in one round, and whether each applies to all repos (`--global`)
or this repo only. Never guess a value.

| Key | Meaning | Example |
| --- | --- | --- |
| `open-pr.githubUser` | Login that opens the PRs; never picked as reviewer. Must be non-empty | `octocat` |
| `open-pr.titlePrefix` | Title prefix; may use `{base}`, `{target}`, `{branch}`, `{issue}` | `[{target}] [{branch}]` |
| `open-pr.testBranch` | Glob of test branches; the highest version-sorted match gets a PR | `test/cycle-*` |
| `open-pr.prodLabel` | Label for the default-branch PR | `ready-to-release` |

```bash
git config --global open-pr.githubUser octocat
git config open-pr.testBranch ''   # empty = answered "none"
git config --get-regexp '^open-pr\.'   # show current values
```

## Run

1. Read `git log --oneline <default>..HEAD` and the diff. If the branch
   carries a Linear key (`ray/feat/eng-123` → `ENG-123`), read the issue for
   intent (`linear-cli` skill, when installed). The driver takes the first
   `word-123` in the branch as the key; when that is not an issue
   (`fix/utf-8-decode` → `UTF-8`), pass `--no-issue`.
2. Write the body to a file, `/tmp/<key>/pr-body.md` (or `/tmp/pr-body.md`
   without a key), with your file-writing tool so parallel PRs don't clobber it.
   Always pass `--body-file`; an inline `--body` corrupts backticks, `$` and
   quotes. With neither, the body falls back to `--fill`.
3. Run the driver — both PRs when `testBranch` is set, else the default-branch
   PR only:

```bash
DRIVER=~/.agents/skills/open-pr/scripts/create-pr.sh BODY=/tmp/eng-123/pr-body.md
$DRIVER --desc "feat: add plan selector" --body-file "$BODY"         # default target(s)
$DRIVER prod --desc "..." --body-file "$BODY"                        # default branch only
$DRIVER test --desc "..." --body-file "$BODY"                        # newest test branch only
$DRIVER test --base test/cycle-114 --desc "..." --body-file "$BODY"  # specific test branch
$DRIVER prod --reviewer octocat --desc "..." --body-file "$BODY"     # force reviewer
$DRIVER --dry-run                                                    # preview only
```

4. Read the driver's full output (don't `tail` it) and report each PR's URL,
   base and title from its `── TEST PR ──` / `── PROD PR ──` block. On
   `REVIEWER-NEEDED <url>`, ask the user who reviews,
   then `gh pr edit <url> --add-reviewer <login>`. Never guess a reviewer.

## Title

`<titlePrefix> <type: description>`, e.g.
`[main] [ray/feat/eng-123] feat: add plan selector`. `{base}` is the base
branch (`main`, `test/cycle-12`), `{target}` is `test` for the test PR and the
base branch for the prod PR, `{branch}` the head, `{issue}` the Linear key
(empty brackets are dropped). Don't type a branch name into the prefix: a
literal `[main]` lands on the test PR too.
`--desc` is one English conventional-commit subject for the whole PR; without
it the last commit subject is used, so always pass it for multi-commit PRs.
Leave the issue key out of it: when the prefix already names the issue
(through `{branch}` or `{issue}`), the driver drops a trailing `(ENG-123)`.

## Body

Language follows the repo's recent merged PRs (`gh pr list --state merged
--limit 5 --json body`) unless the user says otherwise; if they're bilingual,
write each section in both. Plain words, but completeness beats brevity: a
reviewer must understand every meaningful change, why, and what was given up
from the body alone.

```markdown
Fixes ENG-123

## What changed
<Every meaningful change, one plain point each. Group by area if large.>

## Why
<The problem or goal.>

## Tradeoffs
<What was given up, alternatives, limits, risks. "None" only when true.>
```

First line: `Fixes`/`Closes` ENG-123 when merging finishes the issue,
`Part of`/`Ref` ENG-123 when it doesn't; omit without an issue. With several
linked PRs, Linear moves the issue only after the last one merges.

## Driver behavior

- **test:** base is `--base`, else the highest remote branch matching
  `testBranch` (`sort -V`). No label, no reviewer (CODEOWNERS requests are
  stripped).
- **prod:** base is `--base` (lone `prod` run only), else `origin/HEAD`, else
  `gh`'s default. Gets `prodLabel`; reviewer is `--reviewer`, else the most
  frequent recent author of the first 15 changed files, excluding
  `githubUser` and bots. Pass `--reviewer` when that pick is wrong.
- In `both` mode a test PR that can't be opened (no test branch, or it
  already exists) doesn't block the prod PR. A failed push stops the run
  before any PR is opened.
- Every `gh` call runs as `githubUser` via a process-scoped `GH_TOKEN`; the
  active account is never switched. The push uses git's own credentials.

## Errors

- `✗ Working tree not clean` / `✗ On protected branch` — commit or stash, or
  switch to the feature branch.
- `✗ gh has no login for '<user>'` — `gh auth login` for that account.
- `✗ test: no remote branch matches …` — run `prod`, pass `--base`, or set
  `open-pr.testBranch ''` for this repo.
- `✗ Push failed; no PR opened` — report git's error; never force-push to get
  past it.
- `a pull request for branch ... already exists` — push to update it instead.
- TLS or timeout from `gh pr create` — check `gh pr list --head <branch>`
  before re-running to avoid a duplicate.
