---
name: bugs-to-properties
description: Mine a repo's fixed bugs — fix and hotfix commits, reverts, closed bug issues, regression tests — group them by the rule each broke, and turn every group into a property-based test of the general rule. Proves each property fails on the pre-fix code and passes on HEAD, pins the historic failing input, and reports bugs that aren't property-shaped and new counterexamples on HEAD. Use when the user asks to turn past bugs into property tests, harden against regressions, mine git history for bugs, add property-based / generative / fuzz tests from bug history, 把修过的 bug 变成属性测试, 回归测试, or runs /bugs-to-properties. Not for fixing a current bug (use diagnosing-bugs) or general test writing.
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# bugs-to-properties

Every fixed bug shows a rule the code once broke. Write the rule as a
property test so the whole class can't return. Find every bug, but write
properties only for property-shaped ones — forcing one onto a copy change
yields a tautology.

## Step 0 — Setup

1. Clean tree, else stop and ask. Branch `test/bug-properties` from HEAD.
   Never push.
2. Find the test commands and make the suite run; already-failing tests are
   the baseline.
3. Use an installed property-testing library. If none, pick the mature one,
   confirm its exact registry name, and ask once before adding it as a dev
   dependency: `fast-check` (JS/TS), `hypothesis` (Python),
   `pgregory.net/rapid` or `testing/quick` + fuzzing (Go), `proptest` (Rust),
   `jqwik` / Kotest (JVM), `FsCheck` / `CsCheck` (.NET); PHP — a maintained
   Packagist one (e.g. `giorgiosironi/eris`), else a seeded generator loop.

## Step 1 — Harvest

Record each bug once, newest first (progress every 50):

- Commit subjects with `fix`, `bug`, `hotfix`, `regression`, `patch`,
  `crash`, `fix(...)`, and merges of `fix/`/`hotfix/` branches.
- Reverts — the reverted change was the bug.
- Closed bug issues (`gh issue list --label bug --state closed`, `linear`),
  linked to fixes by ID. Read-only.
- Existing regression tests and changelog "Fixed" entries.

Per bug: fix commit, files, symptom, root cause (from diff, message, issue).

## Step 2 — Triage and group

- **Property-shaped:** the fix enforces a rule over many inputs or states —
  boundary, parsing, rounding, ordering, uniqueness, state transition, round
  trip, idempotency, conservation, no crash.
- **Already covered** by an existing property — prove it in Step 4 instead.
- **Not property-shaped:** copy, config, dependency bump, external service
  behavior, races needing real infrastructure. Name the fitting test type.
- **Gone:** the code no longer exists.

Group by broken rule: five off-by-one date-range fixes are one property
("the range holds exactly start..end inclusive, across month, year, leap-day
and DST boundaries").

## Step 3 — Write properties

1. **State the rule in plain words** from intent (issue, spec, message,
   callers), never from the current code — an oracle that re-implements the
   function proves nothing.
2. **Pattern:** round trip; oracle (fast path = obviously-correct version);
   invariant (sorted, non-negative, conserved); idempotency; metamorphic
   (adding a filter never adds results); no crash (result or typed error);
   stateful (random operation sequences vs an in-memory model).
3. **Generators** cover the bug's region and beyond: empty, zero, negative,
   max, Unicode, null, leap days, DST, duplicates. Build valid inputs by
   construction rather than filtering; keep shrinking on.
4. **Pin the historic input** as an explicit example (`@example`,
   `fc.assert(…, { examples })`, a seed file).
5. Place it beside the module's tests, in their style. Name the rule, not the
   ticket. Stay near the suite's per-test time budget; tag heavier runs as
   slow.

## Step 4 — Prove it catches the bug

For **every** bug in the group:

1. `git worktree add "$(mktemp -d)/<short-hash>" <fix>^` — outside the repo,
   so its globs don't pick it up. If that tree won't build, use a HEAD
   worktree with `git revert --no-commit <fix>`.
2. Copy the property in (adapt only changed signatures). It must **fail**,
   with a shrunk counterexample showing the original symptom.
3. On HEAD, it must **pass** three times with different seeds.

- Passes pre-fix → strengthen the generator or rule; if you can't, report
  "not caught".
- Fails on HEAD → a live bug (report the minimal counterexample; don't fix)
  or a wrong rule (re-read intent). Never weaken a property to pass.
- Flaky on HEAD → control the time, randomness or ordering in the test.

Remove the worktrees. Commit coherent groups as
`test: add property tests for <rule>`.

## Step 5 — Report

```markdown
| Bug (fix commit) | Rule it broke | Property test | Fails pre-fix | Passes HEAD |
| --- | --- | --- | --- | --- |
| a1b2c3d fix: negative qty in cart | quantity is always ≥ 1 | cart.test.ts:42 | ✅ | ✅ |
```

1. **Counts:** bugs per source; per bucket; properties written; bugs caught
   of those targeted.
2. **New bugs on HEAD:** minimal counterexample and repro command.
3. **Not caught**, and why.
4. **Not property-shaped**, grouped by reason, with the fitting test type.
5. **Commits:** branch, hashes, and any dependency added.
