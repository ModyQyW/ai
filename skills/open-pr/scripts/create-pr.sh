#!/usr/bin/env bash
# Driver for the open-pr skill: open PR(s) from the current branch.
#
#   create-pr.sh [both|test|prod] [--desc <text>] [--body <text>|--body-file <path>]
#                [--base <branch>] [--reviewer <login>] [--no-issue] [--dry-run]
#
# Settings live in git config (repo-local overrides --global), section `open-pr`:
#   open-pr.githubUser   GitHub login that opens the PRs (required, non-empty)
#   open-pr.titlePrefix  text before every title; may use {base} {target} {branch} {issue}; "" = none
#   open-pr.testBranch   glob of test branches, e.g. test/cycle-*; "" = no test PR
#   open-pr.prodLabel    label for the default-branch PR; "" = none
# A key that was never set makes the driver print `CONFIG-NEEDED <keys>` and
# exit 3, so the agent asks the user and records the answers. A key set to ""
# counts as answered.
#
# Title: <titlePrefix> <type: description>. --desc gives the description;
# without it, the last commit subject is used. A trailing "(ENG-123)" is dropped
# when the prefix already names that issue. The issue key is read from the
# branch name; --no-issue drops it when that match is not an issue (utf-8).
# Body: --body-file wins, then --body, else --fill (commit messages).
#
# It CREATES by default (pushes the branch and opens the PRs). --dry-run prints
# the plan and stops before pushing or creating anything.
set -euo pipefail

usage="usage: create-pr.sh [both|test|prod] [--desc <text>] [--body <text>|--body-file <path>] [--base <branch>] [--reviewer <login>] [--no-issue] [--dry-run]"

# --- parse args ---
mode=""
case "${1:-}" in both|test|prod) mode="$1"; shift ;; --*|"") ;; *) echo "$usage" >&2; exit 2 ;; esac
dry=""; no_issue=""; base_override=""; reviewer_override=""; desc_override=""; body_override=""; body_file=""
need_value() { case "${2:-}" in ''|--*) echo "✗ $1 needs a value." >&2; exit 2 ;; esac; }
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) dry=1; shift ;;
    --no-issue) no_issue=1; shift ;;
    --desc) need_value --desc "${2:-}"; desc_override="$2"; shift 2 ;;
    --body) need_value --body "${2:-}"; body_override="$2"; shift 2 ;;
    --body-file) need_value --body-file "${2:-}"; body_file="$2"; shift 2 ;;
    --base) need_value --base "${2:-}"; base_override="$2"; shift 2 ;;
    --reviewer) need_value --reviewer "${2:-}"; reviewer_override="$2"; shift 2 ;;
    *) echo "unknown arg: $1" >&2; echo "$usage" >&2; exit 2 ;;
  esac
done

# --- settings ---
missing=()
for key in githubUser titlePrefix testBranch prodLabel; do
  git config --get "open-pr.$key" >/dev/null || missing+=("$key")
done
if [ ${#missing[@]} -gt 0 ]; then
  echo "CONFIG-NEEDED ${missing[*]}"
  echo "  Ask the user, then record each answer: git config [--global] open-pr.<key> '<value>'" >&2
  exit 3
fi
gh_user="$(git config --get open-pr.githubUser)"
title_prefix="$(git config --get open-pr.titlePrefix)"
test_pattern="$(git config --get open-pr.testBranch)"
prod_label="$(git config --get open-pr.prodLabel)"
[ -n "$gh_user" ] || { echo "✗ open-pr.githubUser is empty; set it: git config [--global] open-pr.githubUser <login>" >&2; exit 3; }
[ -n "$mode" ] || { if [ -n "$test_pattern" ]; then mode=both; else mode=prod; fi; }

# --- guards ---
if [ -n "$(git status --porcelain)" ]; then
  echo "✗ Working tree not clean. Commit or stash first." >&2
  git status --short >&2; exit 1
fi
branch="$(git branch --show-current)"
[ -n "$branch" ] || { echo "✗ Detached HEAD; check out a feature branch first." >&2; exit 1; }

# Act as the configured account for this process only, without switching the
# user's active gh account. The token stays in the environment, never printed.
GH_TOKEN="$(gh auth token --user "$gh_user" 2>/dev/null || true)"
[ -n "$GH_TOKEN" ] || { echo "✗ gh has no login for '$gh_user'. Run: gh auth login" >&2; exit 1; }
export GH_TOKEN
actual_user="$(gh api user --jq .login 2>/dev/null || true)"
[ "$actual_user" = "$gh_user" ] || { echo "✗ gh token resolves to '${actual_user:-nothing}', expected '$gh_user'." >&2; exit 1; }

git fetch origin --quiet

default_branch="$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null | sed 's|^origin/||' || true)"
[ -n "$default_branch" ] || default_branch="$(gh repo view --json defaultBranchRef --jq .defaultBranchRef.name 2>/dev/null || true)"
[ -n "$default_branch" ] || { echo "✗ Could not resolve the default branch. Run: git remote set-head origin --auto" >&2; exit 1; }

# Unquoted $test_pattern is a deliberate glob match.
# shellcheck disable=SC2053
if [ "$branch" = "$default_branch" ] || { [ -n "$test_pattern" ] && [[ "$branch" == $test_pattern ]]; }; then
  echo "✗ On protected branch '$branch'. Switch to a feature branch first." >&2; exit 1
fi

warn_if_missing_base() {
  git rev-parse --verify --quiet "origin/$1" >/dev/null || echo "⚠ origin/$1 not found — the PR may fail." >&2
}

# Linear issue key from the branch (ray/feat/eng-123 → ENG-123); empty if none.
issue=""
[ -n "$no_issue" ] || issue="$(printf '%s' "$branch" | grep -oiE '[a-z][a-z0-9]*-[0-9]+' | head -1 | tr '[:lower:]' '[:upper:]' || true)"
desc="${desc_override:-$(git log -1 --format=%s 2>/dev/null || true)}"

# Fill the prefix placeholders; drop brackets left empty by a missing issue key.
# Args: <base branch> <target>, where target is "test" for a test PR and the base for a prod PR.
title_for() {
  local t="$title_prefix" d="$desc" repeated_issue="^(.*[^ ]) *\\($issue\\)\$"
  t="${t//\{base\}/$1}"; t="${t//\{target\}/$2}"; t="${t//\{branch\}/$branch}"; t="${t//\{issue\}/$issue}"
  # Commit subjects often end in "(ENG-123)". When the prefix already names the
  # issue (through {branch} or {issue}), that ending would say it twice.
  shopt -s nocasematch
  if [ -n "$issue" ] && [[ "$t" == *"$issue"* ]] && [[ "$d" =~ $repeated_issue ]]; then d="${BASH_REMATCH[1]}"; fi
  shopt -u nocasematch
  t="$(printf '%s %s' "$t" "$d" | sed -e 's/\[\]//g' -e 's/  */ /g' -e 's/^ //' -e 's/ $//')"
  printf '%s' "$t"
}

if [ -n "$body_file" ]; then
  [ -f "$body_file" ] || { echo "✗ --body-file: no such file: $body_file" >&2; exit 2; }
  body_args=(--body-file "$body_file")
elif [ -n "$body_override" ]; then body_args=(--body "$body_override")
else body_args=(--fill); fi

# Most frequent recent author of the changed files, excluding the PR author and
# bots. GitHub resolves each commit to a login, so no email mapping is needed.
# Every pipeline ends in `|| true`: under `set -euo pipefail` a no-match grep
# would otherwise abort the script.
derive_reviewer() {
  local base="$1" slug files logins=""
  slug="$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)"
  [ -n "$slug" ] || return 0
  # shortcut: one API call per file, capped at 15 files; --reviewer overrides when the pick misses.
  files="$(git diff --name-only "origin/$base...HEAD" 2>/dev/null | head -15 || true)"
  [ -n "$files" ] || return 0
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    logins="$logins $(gh api -X GET "repos/$slug/commits" -f path="$f" -f per_page=5 --jq '.[].author.login // empty' 2>/dev/null || true)"
  done <<<"$files"
  # shellcheck disable=SC2086
  printf '%s\n' $logins | grep -v '\[bot\]$' | grep -vxF "$gh_user" | sort | uniq -c | sort -rn | awk 'NR==1{print $2}' || true
}

# `exit`, not `return`: open_test runs under `||`, where `set -e` is off, and a
# PR opened after a rejected push would show the old remote commits.
pushed=""
ensure_pushed() {
  [ -n "$dry" ] && return 0
  [ -n "$pushed" ] && return 0
  git push origin HEAD --set-upstream >&2 || { echo "✗ Push failed; no PR opened." >&2; exit 1; }
  pushed=1
}

# Test PRs carry no reviewer, but CODEOWNERS makes GitHub request some the
# moment a PR opens, so strip them right after creation. Users are removed by
# login, teams by `owner/slug`.
strip_reviewers() {
  local url="$1" owner users teams args=()
  users="$(gh pr view "$url" --json reviewRequests --jq '.reviewRequests[].login // empty' 2>/dev/null || true)"
  teams="$(gh pr view "$url" --json reviewRequests --jq '.reviewRequests[].slug // empty' 2>/dev/null || true)"
  [ -z "$users$teams" ] && return 0
  owner="$(gh repo view --json owner --jq .owner.login 2>/dev/null || true)"
  for u in $users; do args+=(--remove-reviewer "$u"); done
  for t in $teams; do [ -n "$owner" ] && args+=(--remove-reviewer "$owner/$t"); done
  if [ ${#args[@]} -gt 0 ] && gh pr edit "$url" "${args[@]}" >/dev/null 2>&1; then
    echo "  Stripped auto-requested reviewer(s) from test PR:${users:+ $users}${teams:+ $teams}"
  fi
}

open_test() {
  local target url title
  if [ -n "$base_override" ]; then target="$base_override"
  elif [ -n "$test_pattern" ]; then
    target="$(git branch -r --list "origin/$test_pattern" | sed 's|^ *origin/||' | sort -V | tail -1 || true)"
  else target=""; fi
  if [ -z "$target" ]; then echo "✗ test: no remote branch matches '${test_pattern:-<unset>}'; pass --base <branch>." >&2; return 1; fi
  warn_if_missing_base "$target"
  title="$(title_for "$target" test)"
  echo "── TEST PR ──"
  echo "  Base:     $target"
  echo "  Title:    $title"
  echo "  Reviewer: none (any CODEOWNERS auto-request is stripped)"
  if [ -n "$dry" ]; then echo "  (dry-run) gh pr create --base $target --head $branch --title '$title' ${body_args[*]}"; return 0; fi
  ensure_pushed
  # Without a URL, gh would act on the branch's newest PR, which is the prod one.
  url="$(gh pr create --base "$target" --head "$branch" --title "$title" "${body_args[@]}")" || return 1
  echo "$url"
  strip_reviewers "$url"
}

open_prod() {
  local target reviewer url title label_args=()
  if [ -n "$base_override" ] && [ "$mode" = "prod" ]; then target="$base_override"; else target="$default_branch"; fi
  warn_if_missing_base "$target"
  reviewer="${reviewer_override:-$(derive_reviewer "$target")}"
  title="$(title_for "$target" "$target")"
  [ -n "$prod_label" ] && label_args=(--label "$prod_label")
  echo "── PROD PR ──"
  echo "  Base:     $target"
  echo "  Title:    $title"
  echo "  Label:    ${prod_label:-none}"
  echo "  Reviewer: ${reviewer:-<none — will ask>}"
  if [ -n "$dry" ]; then echo "  (dry-run) gh pr create --base $target --head $branch --title '$title' ${body_args[*]} ${label_args[*]:-}"; return 0; fi
  ensure_pushed
  url="$(gh pr create --base "$target" --head "$branch" --title "$title" "${body_args[@]}" ${label_args[@]+"${label_args[@]}"})"
  echo "$url"
  # No reviewer, or the assignment failed: don't guess, signal the agent to ask.
  if [ -n "$reviewer" ] && gh pr edit "$url" --add-reviewer "$reviewer" >/dev/null 2>&1; then
    echo "  Assigned reviewer: $reviewer"
  else
    echo "REVIEWER-NEEDED $url"
    echo "  ⚠ No reviewer assigned. Ask the user, then: gh pr edit $url --add-reviewer <login>" >&2
  fi
}

case "$mode" in
  test) open_test ;;
  prod) open_prod ;;
  # A test PR that can't be opened (no test branch, or it already exists) must not block the prod PR.
  both) open_test || echo "⚠ Test PR not opened; continuing with the prod PR." >&2; open_prod ;;
esac
