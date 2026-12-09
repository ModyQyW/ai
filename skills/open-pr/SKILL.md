---
name: open-pr
description: Open GitHub pull requests from the current branch, linked to the branch's Linear issue — one to the default branch and, when the repo uses test branches, one to the newest test branch (e.g. test/cycle-12). Pushes and creates by default, derives a reviewer from who edited the changed files, and writes a complete plain-language body. Asks once for the PR title prefix, GitHub account, test-branch pattern and label, then remembers them in git config. Use when the user runs /open-pr or asks to "create a PR", "open a PR", "PR to main", "PR to test", "提 PR", "开个 PR", "提 test PR".
compatibility: Requires git, bash and the GitHub CLI (gh) logged in to the configured account.
---

# open-pr

Open PR(s) from the current feature branch with `scripts/create-pr.sh` (run it
from the repo, by its installed path, e.g.
`~/.claude/skills/open-pr/scripts/create-pr.sh`). It **creates by default** —
pushes the branch and opens the PRs; `--dry-run` only prints the plan.

## Settings — ask once, then remember

The driver reads four git config keys (repo-local overrides `--global`). If
any was never set it prints `CONFIG-NEEDED <keys>` and exits 3. Then ask the
user for the missing ones in one question round, and whether they apply to
**all repos** (`--global`) or **this repo only**:

| Key | Meaning | Example |
| --- | --- | --- |
| `open-pr.githubUser` | GitHub login that opens the PRs and is never picked as reviewer | `octocat` |
| `open-pr.titlePrefix` | Text before every title; may use `{base}`, `{branch}`, `{issue}` | `[{base}] [{branch}]` |
| `open-pr.testBranch` | Glob of test branches; the highest version-sorted match gets a PR | `test/cycle-*` |
| `open-pr.prodLabel` | Label for the default-branch PR | `ready-to-release` |

Record each answer, then re-run:

```bash
git config --global open-pr.githubUser octocat
git config --global open-pr.titlePrefix '[{base}]'
git config open-pr.testBranch 'test/cycle-*'   # this repo only
git config open-pr.prodLabel ''                # '' = answered "none"
```

An empty value counts as answered ("no prefix", "no test branch", "no
label"); only `githubUser` must be non-empty. Never guess a value — the user
picks. To change one later, set it again; `git config --get-regexp '^open-pr\.'`
shows the current ones.

## Run

1. Read the change: `git log --oneline <default>..HEAD` and the diff. If the
   branch carries a Linear issue key (`ray/feat/eng-123` → `ENG-123`), read
   the issue for intent (the `linear-cli` skill, when installed).
2. Write the body to a file with the Write tool (see Body), under the issue
   key so parallel PRs can't clobber it: `/tmp/eng-123/pr-body.md`, or
   `/tmp/pr-body.md` without a key.
3. Run the driver — both PRs by default when `testBranch` is set, else the
   default-branch PR only:

```bash
DRIVER=~/.claude/skills/open-pr/scripts/create-pr.sh
BODY=/tmp/eng-123/pr-body.md
$DRIVER --desc "feat: add plan selector" --body-file "$BODY"            # default target(s)
$DRIVER prod --desc "fix: null warehouse crash" --body-file "$BODY"     # default branch only
$DRIVER test --desc "..." --body-file "$BODY"                           # newest test branch only
$DRIVER test --base test/cycle-114 --desc "..." --body-file "$BODY"     # a specific test branch
$DRIVER prod --reviewer octocat --desc "..." --body-file "$BODY"        # force reviewer
$DRIVER --dry-run                                                       # preview only
```

Prefer `--body-file` over `--body "…"`: a body full of backticks, `$`, quotes
and `##` gets corrupted as an inline shell argument. Without either, the body
falls back to `--fill` (commit messages).

4. Report the PR URL(s). If the output has `REVIEWER-NEEDED <url>`, ask the
   user who should review, then `gh pr edit <url> --add-reviewer <login>`.
   Never guess a reviewer.

The user asking for a PR is the go-ahead to create it. Use `--dry-run` first
only when the target or reviewer is in doubt and you want to show the user.

## Title

`<titlePrefix> <type: description>` — with prefix `[{base}] [{branch}]`:
`[main] [ray/feat/eng-123] feat: add plan selector`.

- `{base}` → target branch, `{branch}` → head branch, `{issue}` → Linear key
  from the branch (empty brackets are removed when there is none).
- `--desc` is one conventional-commit subject for the whole PR, in English.
  Without it the last commit subject is used, so always pass it for a
  multi-commit PR.

## Body

Language: follow the repo's recent merged PRs (`gh pr list --state merged
--limit 5 --json body`) unless the user says otherwise; when they are
bilingual, write each section in both languages.

Use plain words a non-expert gets on first read — but **completeness beats
brevity**: cover every meaningful change, why it was made, and what was given
up. A reviewer should understand the whole PR from the body alone.

```markdown
Fixes ENG-123

## What changed
<Every meaningful change, one plain-language point each. Group by area if large.>

## Why
<The problem it solves or the goal.>

## Tradeoffs
<What was given up, alternatives considered, known limits or risks. "None"
only when there genuinely are none.>
```

**Linear link.** Put the magic word + key on the first line: `Fixes ENG-123`
(or `Closes`/`Resolves`) when merging this PR finishes the issue, `Part of
ENG-123` (or `Ref`) when it doesn't. Linear also links any PR whose branch
name contains the key; with several linked PRs, the issue moves only after the
last one merges. Omit the line when there is no issue.

## What the driver does

| Mode | Base | Label | Reviewer |
| --- | --- | --- | --- |
| test | `--base`, else highest remote branch matching `testBranch` (`sort -V`, so `cycle-116` beats `cycle-99`) | none | none — CODEOWNERS auto-requests are stripped |
| prod | `--base` (lone `prod` run only), else `origin/HEAD`, else the repo's default from `gh` | `prodLabel` | `--reviewer`, else derived |

- Refuses a dirty tree, a detached HEAD, and running on the default branch or
  a test branch.
- Runs every `gh` call as `githubUser` via a process-scoped `GH_TOKEN` from
  `gh auth token --user`, so it never switches the user's active account, and
  aborts if that login is missing.
- Derived reviewer: the most frequent recent GitHub author of the changed
  files (first 15, path-sorted), excluding `githubUser` and bots. Pass
  `--reviewer` when the pick is wrong for the change.
- In `both` mode a missing test branch doesn't block the default-branch PR.

## Troubleshooting

- `CONFIG-NEEDED …` — see Settings.
- `✗ Working tree not clean` — commit or stash, then retry.
- `✗ On protected branch` — switch to the feature branch.
- `✗ gh has no login for '<user>'` — `gh auth login` for that account. The
  push itself uses git's own credentials (SSH key or credential helper), not
  `gh`.
- `✗ test: no remote branch matches …` — the repo has no test branches; run
  `prod`, pass `--base`, or set `open-pr.testBranch ''` for this repo.
- `a pull request for branch ... already exists` — push new commits to update
  it instead of re-running.
- A TLS or timeout error from `gh pr create` is usually transient — check
  `gh pr list --head <branch>` before re-running, so you don't open a
  duplicate.
