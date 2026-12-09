---
name: invariant-hunt
description: Discover the implicit invariants a codebase relies on but never states — data, uniqueness, ordering, conservation, state-machine, concurrency and API-contract rules hidden in assumptions, comments, validation and database constraints — state each one precisely, try to break it with data checks, property tests or model checking, and prove the high-risk survivors with a formal tool (TLA+, Alloy, Z3/SMT, Dafny, Kani, CBMC). Ends with an invariant register that marks each one proven (and against what — the code or a model), refuted with a minimal reproducible counterexample, bounded, tested-only, or not attempted. Read-only on source code. Use when the user asks to find implicit invariants or hidden assumptions, formally verify or prove code properties, find counterexamples, model-check a state machine or protocol, 找出隐式不变量, 形式化验证, 证明或找反例, or runs /invariant-hunt. Not for turning past bugs into tests (use bugs-to-properties).
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# invariant-hunt

Find the rules the code silently depends on, then break or prove each one.

Two honest limits shape the work. "All invariants" has no natural end, so
discovery is systematic and ranked, not exhaustive. Proving arbitrary program
properties is undecidable, and most application languages have no practical
whole-code prover, so every "proven" says **what** was proven: the code
itself, the code within a bound, or a model of the code.

**Read-only on source.** Tests, models and proof files go in
`.invariant-hunt/` at the repo root (add it to `.git/info/exclude`). A refuted
invariant is a bug: report it, don't fix it. Landing tests or enforcement
happens only after the user approves.

## Step 1 — Discover

Sweep each source and write down every rule the code assumes:

- **Stated, maybe unenforced:** comments and docs with "must", "never",
  "always", "assumes", "can't happen", "should not"; ADRs; API docs.
- **Enforced in one layer only:** asserts, validation, DB constraints
  (`UNIQUE`, `NOT NULL`, foreign keys, `CHECK`) — compare layers; a rule
  checked by the API but not the database (or the reverse) is a prime
  candidate, as is every write path that skips the validation.
- **Implied by code:** unchecked `[0]` or `first()` (non-empty), non-null
  assertions and `unwrap`, binary search or merge (sorted input), division
  (non-zero), throwing `default`/`else` branches (unreachable), cache keys
  (deterministic results), retries and webhooks (idempotency), money and
  quantity math (sign, rounding, conservation), status fields (allowed
  transitions), timestamps (`created_at ≤ updated_at`), locks and
  transactions (no lost update, at-most-once), pagination (no duplicates or
  gaps), serialization (round trip), callers of another service (contract).
- **Implied by data:** run the invariant as a query against a local or
  staging database — e.g. `SELECT count(*) FROM orders o WHERE total <>
  (SELECT sum(amount) FROM order_items WHERE order_id = o.id)`. Violations in
  real data are counterexamples found for free. Production only when the
  user points you at it, read-only, aggregate counts only.

Record each invariant:

| Field | Content |
| --- | --- |
| ID | `INV-01` … |
| Statement | plain words |
| Formal | a predicate over inputs, state or traces |
| Relied on at | `file:line` of the code that breaks if it's false |
| Enforced at | `file:line`, or "nowhere" |
| Impact if false | what breaks, for whom |

## Step 2 — Rank

Score each by impact (money, data loss or corruption, security > crash >
wrong display) × exposure (enforced nowhere, many writers, concurrent paths,
external input). Every invariant goes through Step 3; the top of the ranking
— by default the top 10, or what the user sets — goes through Step 4.

## Step 3 — Try to refute (cheapest first)

1. **Data check** (Step 1 query), if not done.
2. **Property test or fuzzing on the real code:** generated inputs, or random
   operation sequences against a small in-memory model for stateful rules.
   Use the stack's library (`fast-check`, `hypothesis`, `rapid`, `proptest`,
   `jqwik`, native fuzzers) — prefer one already installed.
3. **Concurrency:** stress the real code under the race detector (`go test
   -race`, ThreadSanitizer) or model-check it (Step 4).

For each counterexample:

- Shrink it to the minimal case.
- Reproduce it against the real code with a failing test or script.
- Confirm it's reachable from a real entry point (route, job, CLI). A
  counterexample only reachable through an internal call means the invariant
  holds conditionally: restate it with the precondition and keep going.

## Step 4 — Prove the survivors

Choose the tool by the shape of the invariant, and check its current docs
and install steps before use:

| Shape | Tool | What gets proven |
| --- | --- | --- |
| Arithmetic or branch logic of a pure function | Z3 (`z3-solver`), CrossHair (Python), Dafny | the function as encoded — tie it to the code with a property test of code vs encoding |
| Rust | Kani (bounded); Verus, Creusot, Prusti (unbounded, with annotations) | the code itself |
| C / C++ | CBMC (bounded), Frama-C WP | the code itself |
| State machine, protocol, concurrency, distributed flow | TLA+ with TLC or Apalache; TLAPS for unbounded proofs | the spec |
| Relations in a data model (ownership, uniqueness, reachability) | Alloy | the model, within its scope |
| App code in Go, JS/TS, PHP, Python, JVM | no practical whole-code prover: model the logic in one of the tools above | the model only |

Rules for every proof:

- **Map the model to the code:** each action, state variable and constraint
  cites the `file:line` it came from. Anything modelled more simply than the
  code (retries, timeouts, failures, partial writes) is listed as a gap.
- **Say the bound:** "no counterexample with up to 3 workers and 4 orders"
  is a bounded check, not a proof. Use the word "proven" only for unbounded
  results.
- **Close the gap:** for a model-only proof, add a conformance property test
  that drives the real code and the model with the same operations and
  compares states, so code drifting from the model is caught.
- A proof attempt that times out or needs more annotation than the budget
  allows ends as "tested, not proven" — say what blocked it.

## Step 5 — Report

```markdown
| ID | Invariant | Relied on | Enforced | Status | Evidence |
| --- | --- | --- | --- | --- | --- |
| INV-03 | order total = sum of line items | billing.ts:88 | nowhere | ❌ Refuted | 2 rows in staging; repro .invariant-hunt/inv03.test.ts |
| INV-07 | job runs at most once per key | worker.go:41 | lock.go:12 | ✅ Proven (model) | .invariant-hunt/jobs.tla; gap: lock lease expiry not modelled |
```

Status values: ❌ Refuted · ✅ Proven (code) · ✅ Proven (model) · ☑️
Bounded (state the bound) · 🧪 Tested, not proven (state the case count) ·
⏭️ Not attempted (rank too low).

Then, in order:

1. **Refuted invariants:** minimal counterexample, the command that
   reproduces it, the entry point that reaches it, and the impact.
2. **Model-to-code gaps** for every model-based result.
3. **Proposed enforcement** for high-impact invariants enforced nowhere — a
   DB constraint, a type, an assert at the boundary, or a property test —
   one line each. Proposals only.
4. **Artifacts:** paths of tests, models and proofs in `.invariant-hunt/`,
   and an offer to land the property tests and conformance tests in the
   suite.
