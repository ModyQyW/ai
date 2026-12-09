---
name: bugs-to-properties
description: Mine a repo's history of fixed bugs — fix and hotfix commits, reverts, closed bug issues, existing regression tests — group them by the rule each one broke, and turn every group into a property-based test that checks the general rule across generated inputs, not just the one failing example. Proves each property fails on the pre-fix code and passes on HEAD, keeps the historic failing input as a pinned example, and reports the bugs that aren't property-shaped and any new counterexamples found on HEAD. Use when the user asks to turn past bugs into property tests, harden against regressions, mine git history for bugs, add property-based / generative / fuzz tests from bug history, 把修过的 bug 变成属性测试, 回归测试, or runs /bugs-to-properties. Not for fixing a current bug (use diagnosing-bugs) or general test writing.
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# bugs-to-properties

Every fixed bug is evidence of a rule the code once broke. Write that rule
down as a property test so the whole class of bug — not just the one input —
can't come back.

"Every bug ever" is the scope for **finding** bugs. Only the property-shaped
ones get a property test; the rest are reported with the test type that would
fit them. Forcing a property onto a copy change produces a tautology.

## Step 0 — Preconditions

1. Clean working tree (`git status --porcelain` empty), else stop and ask.
   Work on a branch `test/bug-properties` from HEAD. Never push.
2. Find the test commands (package scripts, Makefile, CI config,
   `AGENTS.md`) and make the suite run. Record tests already failing — they
   are the baseline.
3. Find the property-testing library. Use one already installed. If none is,
   pick the mature one for the stack, confirm the exact package name in its
   registry, and ask the user once before adding it as a dev dependency:

   | Stack | Library |
   | --- | --- |
   | JS / TS | `fast-check` |
   | Python | `hypothesis` |
   | Go | `pgregory.net/rapid`, or stdlib `testing/quick` + native fuzzing |
   | Rust | `proptest` |
   | JVM | `jqwik`; Kotest property tests for Kotlin |
   | .NET | `FsCheck`, `CsCheck` |
   | PHP | check Packagist for a maintained one (e.g. `giorgiosironi/eris`); else a seeded generator loop in the existing test framework |

## Step 1 — Harvest the bugs

Collect from every source; record each bug once:

- `git log --format='%H %s'` subjects with `fix`, `bug`, `hotfix`,
  `regression`, `patch`, `crash`, conventional `fix:`/`fix(...)`, and merges of
  `fix/`/`hotfix/` branches.
- Reverts (`This reverts commit …`): the reverted change was the bug.
- Closed issues labelled bug, through the tracker's CLI (`gh issue list
  --label bug --state closed`, `linear`), linked to fix commits by ID.
  Read-only.
- Existing regression tests and changelog "Fixed" entries.

For each bug record: fix commit, files touched, symptom, and the root cause
read from the diff, message and issue. Work newest first; with hundreds of
bugs, report progress every 50.

## Step 2 — Triage and group

Sort each bug into one bucket:

- **Property-shaped:** the fix enforces a rule over a space of inputs or
  states — a boundary, parsing, rounding, ordering, uniqueness, a state
  transition, a round trip, idempotency, conservation of a total, no crash on
  any input.
- **Already covered:** an existing property test would have caught it. Prove
  that in Step 4 instead of writing a new one.
- **Not property-shaped:** text or style changes, a config value, a
  dependency bump, behavior of an external service, a race that needs real
  infrastructure. Name the test type that fits (example test, integration,
  contract) and move on.
- **Gone:** the code no longer exists.

Group property-shaped bugs by the rule they broke. Five off-by-one fixes in
date ranges are one property: "the range contains exactly the days from start
to end inclusive, across month, year, leap-day and DST boundaries."

## Step 3 — Write the properties

1. **State the rule in plain words first**, from the intent (issue, spec,
   fix message, callers), never from the current implementation. An oracle
   that re-implements the function under test proves nothing.
2. **Pick the pattern that fits the rule:**
   - round trip — `decode(encode(x)) == x`
   - oracle — the optimized path equals a simple, obviously-correct version
   - invariant — sorted output, balance never negative, totals conserved
   - idempotency — `f(f(x)) == f(x)`; retries change nothing
   - metamorphic — adding a filter never adds results; reordering input
     doesn't change a sum
   - no crash — arbitrary input yields a result or a typed error
   - stateful / model-based — random operation sequences against a small
     in-memory model, for bugs in state machines, caches and queues
3. **Generators** cover the bug's input region and beyond: empty, zero,
   negative, maximum, Unicode, null, leap days, DST shifts, duplicates.
   Generate valid inputs by construction instead of filtering most of them
   away; keep shrinking on so failures come back minimal.
4. **Pin the historic input** as an explicit example (`@example`,
   `fc.assert(…, { examples })`, a regression seed file) so the original
   failure is checked on every run.
5. Put each property beside the existing tests of that module, in their
   style. Name and describe the rule, not the ticket — the bug-to-test map
   lives in the report. Keep the default run time near the suite's current
   per-test budget; use the project's slow-test tag for heavier runs.

## Step 4 — Prove each property catches its bug

A property that passes on the buggy code is decoration. For **every** bug in
the group:

1. Check out the fix's parent in a scratch worktree **outside the repo**, so
   the project's own test, lint and typecheck globs never pick up the old
   copy: `git worktree add "$(mktemp -d)/<short-hash>" <fix>^`. If that tree
   no longer builds, add a worktree at HEAD instead and revert only the fix
   there (`git revert --no-commit <fix>`).
2. Copy the property in, adapting only call signatures that changed since,
   and run it. It must **fail**, and the shrunk counterexample must show the
   original symptom.
3. Run it on HEAD three times with different seeds. It must **pass** every
   time.

Outcomes:

- Passes on pre-fix code → the generator misses the bug's region or the rule
  is too weak. Strengthen it; if you can't, report the bug as "not caught".
- Fails on HEAD → either a live bug (report the minimal counterexample, don't
  fix it — the user decides) or a wrong rule (re-read the intent and fix the
  property). Never weaken a property until it passes.
- Flaky on HEAD → find the nondeterminism (time, randomness, ordering) and
  control it in the test.

Remove the scratch worktrees (`git worktree remove`) when done. Commit the
properties in coherent groups as `test: add property tests for <rule>`.

## Step 5 — Report

```markdown
| Bug (fix commit) | Rule it broke | Property test | Fails pre-fix | Passes HEAD |
| --- | --- | --- | --- | --- |
| a1b2c3d fix: negative qty in cart | quantity is always ≥ 1 | cart.test.ts:42 | ✅ | ✅ |
```

Then:

1. **Counts:** bugs found per source; property-shaped / already covered / not
   property-shaped / gone; properties written; bugs caught out of those
   targeted.
2. **New bugs on HEAD:** each with its minimal counterexample and a command
   that reproduces it.
3. **Not caught:** bugs whose property still passes on pre-fix code, and why.
4. **Not property-shaped:** grouped by reason, with the test type that would
   fit.
5. **Commits:** branch name and hashes, plus the dependency added, if any.
