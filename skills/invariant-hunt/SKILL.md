---
name: invariant-hunt
description: Discover the implicit invariants a codebase relies on but never states — data, uniqueness, ordering, conservation, state-machine, concurrency and API-contract rules hidden in assumptions, comments, validation and database constraints — state each precisely, try to break it with data checks, property tests or model checking, and prove high-risk survivors with a formal tool (TLA+, Alloy, Z3/SMT, Dafny, Kani, CBMC). Ends with an invariant register marking each proven (against the code or a model), refuted with a minimal counterexample, bounded, tested-only, or not attempted. Read-only on source. Use when the user asks to find implicit invariants or hidden assumptions, formally verify or prove code properties, find counterexamples, model-check a state machine or protocol, 找出隐式不变量, 形式化验证, 证明或找反例, or runs /invariant-hunt. Not for turning past bugs into tests (use bugs-to-properties).
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# invariant-hunt

Find the rules the code silently depends on, then break or prove each one.
Discovery is systematic and ranked, not exhaustive. Most languages have no
practical whole-code prover, so every "proven" says what: the code, the code
within a bound, or a model.

**Read-only on source.** Tests, models and proofs go in `.invariant-hunt/`
(add to `.git/info/exclude`). A refuted invariant is a bug: report, don't
fix. Land tests or enforcement only after the user approves.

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

Record: ID (`INV-01`), plain statement, formal predicate, relied on at
(`file:line`), enforced at (`file:line` or "nowhere"), impact if false.

## Step 2 — Rank

Impact (money, data loss, security > crash > wrong display) × exposure
(enforced nowhere, many writers, concurrency, external input). All go
through Step 3; the top 10 (or the user's number) through Step 4.

## Step 3 — Refute, cheapest first

1. Data check.
2. Property test or fuzzing on the real code; stateful rules via random
   operation sequences vs an in-memory model. Prefer an installed library
   (`fast-check`, `hypothesis`, `rapid`, `proptest`, `jqwik`, native fuzzers).
3. Concurrency: race detector (`go test -race`, TSan) or model check.

Per counterexample: shrink it, reproduce it against the real code with a
failing test or script, and confirm a real entry point (route, job, CLI)
reaches it. Reachable only internally → restate the invariant with that
precondition and continue.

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
| INV-07 | job runs at most once per key | worker.go:41 | lock.go:12 | ✅ Proven (model) | .invariant-hunt/jobs.tla; gap: lock lease expiry not modelled |
```

Status: ❌ Refuted · ✅ Proven (code) · ✅ Proven (model) · ☑️ Bounded
(bound) · 🧪 Tested, not proven (case count) · ⏭️ Not attempted.

1. **Refuted:** counterexample, repro command, entry point, impact.
2. **Model-to-code gaps** for each model result.
3. **Proposed enforcement** for high-impact unenforced invariants (DB
   constraint, type, boundary assert, property test), one line each.
4. **Artifacts** in `.invariant-hunt/`, with an offer to land the tests.
