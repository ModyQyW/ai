---
name: invariant-hunt
description: Find the rules a codebase relies on but never states, including the ones its fixed bugs broke, try to break each with data checks and property tests, and prove the high-risk ones with formal tools. Writes nothing tracked until the user approves. Use to find hidden invariants, formally verify code, turn past bugs into property tests, 找隐式不变量, 形式化验证, or /invariant-hunt. For a current bug, use diagnosing-bugs.
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# invariant-hunt

Find the rules the code silently depends on, then break or prove each one.
A fixed bug is the strongest evidence of a rule: the code broke it once.
Discovery is ranked, not exhaustive. Most languages have no practical
whole-code prover, so every "proven" says what: the code, the code within a
bound, or a model.

**Write nothing to the repo until the user approves.** Tests, models and
proofs go in `.invariant-hunt/` (add it to the file `git rev-parse --git-path
info/exclude` prints). A refuted
invariant is a bug: report, don't fix. Cover the whole repo and every source
unless the user narrows the run.

## Step 0 — Setup

1. Make the test suite run; already-failing tests are the baseline.
2. Use an installed property-testing library (`fast-check`, `hypothesis`,
   `rapid`, `proptest`, `jqwik`, `FsCheck`, `eris`, native fuzzers). If
   none, confirm the mature one's exact registry name and ask once before
   adding it as a dev dependency; if declined, write a seeded generator loop.
3. Run scratch tests by path. If the runner can't reach them, use a
   throwaway worktree outside the repo (`git worktree add --detach
   "$(mktemp -d)/head" HEAD`), never the working tree.

## Step 1 — Discover

- **Stated:** comments and docs with "must", "never", "always", "assumes",
  "can't happen"; ADRs; API docs.
- **Enforced in one layer only:** asserts, validation, DB constraints
  (`UNIQUE`, `NOT NULL`, FKs, `CHECK`). A rule the API checks but the DB
  doesn't (or the reverse), or a write path that skips validation, is a prime
  candidate.
- **Implied by code:** unchecked `[0]`/`first()`, `!`/`unwrap`, binary search
  (sorted), division (non-zero), throwing `default` (unreachable), cache keys
  (determinism), retries and webhooks (idempotency), money math (sign,
  rounding, conservation), status fields (transitions), `created_at ≤
  updated_at`, locks and transactions (no lost update), pagination (no dupes
  or gaps), serialization (round trip), service calls (contract).
- **Implied by data:** run it as a query on a local or staging DB, e.g.
  `SELECT count(*) FROM orders o WHERE total <> (SELECT sum(amount) FROM
  order_items WHERE order_id = o.id)`. Production only when the user points
  you at it: read-only, aggregates only.
- **Broken before:** the newest 200 fixed bugs (or the user's number), from
  fix, hotfix and revert commits, merged `fix/` branches, closed bug issues
  (`gh issue list --label bug --state closed`, `linear`; read-only),
  regression tests and changelog "Fixed" entries. Group them by the rule
  each broke: five off-by-one date-range fixes are one invariant. Count by
  reason the bugs with no rule to state (copy, config, dependency bump,
  external service, code now gone); don't force an invariant onto them.

State each rule from intent (issue, spec, comment, callers), never from the
current code: an oracle that re-implements the function proves nothing.
Record: ID (`INV-01`), plain statement, formal predicate, relied on at
(`file:line`), enforced at (`file:line` or "nowhere"), fix commits if broken
before, impact if false.

## Step 2 — Rank

Impact (money, data loss, security > crash > wrong display) × exposure
(enforced nowhere, broken before, many writers, concurrency, external
input). All go through Step 3; the top 10 (or the user's number) through
Step 4.

## Step 3 — Refute, cheapest first

1. Data check.
2. Property test or fuzzing on the real code: round trip, oracle (fast path
   vs an obviously-correct version), idempotency, metamorphic (adding a
   filter never adds results), no crash, or stateful (random operation
   sequences vs an in-memory model). Generators build valid inputs by
   construction and reach the edges: empty, zero, negative, max, Unicode,
   null, leap days, DST, duplicates. Keep shrinking on. Reuse an existing
   property for the rule instead of writing a second one.
3. Concurrency: race detector (`go test -race`, TSan) or model check.

Per counterexample: shrink it, reproduce it against the real code with a
failing test or script, and confirm a real entry point (route, job, CLI)
reaches it. Reachable only internally → restate the invariant with that
precondition and continue.

An invariant **broken before** must also catch its bugs. Each replay costs
a checkout and a build, so replay its newest three fix commits (or the
user's number) and list the rest as not replayed. For each:

1. `git worktree add --detach "$(mktemp -d)/<short-hash>" <fix>^`. If that
   tree won't build, use a HEAD worktree with `git revert --no-commit <fix>`.
2. There the property, adapted only for changed signatures, must **fail**
   with the original symptom; pin the shrunk input as an explicit example.
   If it passes, strengthen the generator or rule, else mark it "not caught
   pre-fix".
3. On HEAD it must **pass** three times with different seeds. A failure
   means a refuted invariant or a wrong rule: re-read the intent, never
   weaken the property. Flaky → control time, randomness or ordering.
4. Remove the worktree.

## Step 4 — Prove survivors

Check each tool's current docs before use.

| Shape | Tool | Proves |
| --- | --- | --- |
| Pure-function arithmetic or branches | Z3, CrossHair (Python), Dafny | the encoding — tie it to the code with a code-vs-encoding property test |
| Rust | Kani (bounded); Verus, Creusot, Prusti | the code |
| C / C++ | CBMC (bounded), Frama-C WP | the code |
| State machine, protocol, concurrency | TLA+ (TLC, Apalache; TLAPS unbounded) | the spec |
| Data-model relations | Alloy | the model, in scope |
| Go, JS/TS, PHP, Python, JVM app code | model it in a tool above | the model only |

- Every model element cites its `file:line`; anything simplified (retries,
  timeouts, failures, partial writes) is a listed gap.
- Bounded checks state the bound; "proven" means unbounded only.
- Model-only proofs get a conformance test driving code and model with the
  same operations and comparing states.
- Timeouts or excess annotation → "tested, not proven", with the blocker.

## Step 5 — Report

```markdown
| ID | Invariant | Relied on | Enforced | Status | Evidence |
| --- | --- | --- | --- | --- | --- |
| INV-03 | order total = sum of line items | billing.ts:88 | nowhere | ❌ Refuted | 2 rows in staging; repro .invariant-hunt/inv03.test.ts |
| INV-05 | quantity is always ≥ 1 | cart.ts:42 | cart.ts:17 | 🧪 Tested, not proven (10k cases) | fails pre-fix a1b2c3d; .invariant-hunt/inv05.test.ts |
| INV-07 | job runs at most once per key | worker.go:41 | lock.go:12 | ✅ Proven (model) | .invariant-hunt/jobs.tla; gap: lock lease expiry not modelled |
```

Status: ❌ Refuted · ✅ Proven (code) · ✅ Proven (model) · ☑️ Bounded
(bound) · 🧪 Tested, not proven (case count) · ⏭️ Not attempted.

1. **Refuted:** counterexample, repro command, entry point, impact.
2. **Model-to-code gaps** for each model result.
3. **Proposed enforcement** for high-impact unenforced invariants (DB
   constraint, type, boundary assert, property test), one line each.
4. **Bug harvest:** bugs per source, where it stopped, bugs with no rule by
   reason, fix commits not replayed, and invariants not caught pre-fix, with
   why.
5. **Artifacts** in `.invariant-hunt/`, any dependency added, and an offer
   to land the tests.

On approval, copy the chosen tests beside the module's tests in their style,
named for the rule and near the suite's per-test time budget, then run the
suite. Don't branch or commit.
