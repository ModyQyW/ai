---
name: perf-100x
description: Find a system's true performance ceiling from first principles and propose 10–100x gains in throughput, latency, capacity, startup, memory or cost per unit — without more resources and without losing functionality, correctness, stability or maintainability. Measures first (production metrics, profiles, benchmarks), computes the hardware floor for every hot path, and questions whether each piece of work needs to happen at all. Read-only until the user approves items from an evidence-based proposal; each approved item is proven by a before/after benchmark. Use when the user asks to make something 10x/100x faster, find performance limits or bottlenecks, scale without more hardware, do a first-principles performance review, 性能提升 100 倍, 找性能瓶颈, 性能极限, or runs /perf-100x. Not for one slow regression or a single bug (use diagnosing-bugs).
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# perf-100x

Find how far a capability is from its physical ceiling, and the cheapest
changes that close the gap. **100x is a question, not a promise:** if the
ceiling is 4x away, say so — never stretch estimates.

Every proposal keeps: same or fewer resources, identical observable
behavior, no new failure modes, maintainable code. An item that trades any of
these says so.

## Step 0 — The metric

1. **Capability:** if unnamed, infer it — server → throughput at a p99
   target; CLI or build → wall time; batch → records/s; UI → interaction and
   load time — and state the assumption. Ask only when readings lead to
   different work.
2. **Measurement:** metric and unit, a realistic workload (production data
   shapes where possible), environment, resource budget, today's number.
3. **Read-only until Step 6:** no tracked-file edits or commits. Local
   profiling, benchmarks and prototypes go in `.perf-100x/` (add to
   `.git/info/exclude`). Production: metrics, logs, traces, `EXPLAIN` only —
   no load tests or writes.

## Step 1 — Map the work

Trace one unit of work entry to exit. Per hop (CPU, memory, disk, network,
DB, cache, queue, external API): what it does, how often per unit (fan-out,
N+1), serial or overlapped. Note ceiling-setting decisions: runtime, data
format, storage engine, protocol, per-item vs batch, sync call chains.

## Step 2 — Measure

Evidence, strongest first: production data (APM traces, slow-query logs,
p50/p99, saturation of CPU, memory, IO, pools) → realistic local profiles →
benchmarks → reading code (label claims that rest on reading alone).

| Need | Tools (check current docs) |
| --- | --- |
| CPU / wall | Go `pprof`, `go tool trace`; Node `--cpu-prof`, `0x`; Python `py-spy`, `scalene`; JVM async-profiler, JFR; PHP SPX, Blackfire; native `perf`, `samply` |
| Off-CPU | Go block/mutex profiles; eBPF `offcputime`; tracing spans |
| Database | `EXPLAIN ANALYZE`, `pg_stat_statements`, MySQL slow log, ORM query counts |
| Load / timing | `k6`, `wrk2`, `oha`; `hyperfine`; the stack's bench harness |
| Browser | DevTools Performance, Lighthouse |

Warm up, run 3+ times, report median and spread; compare only same machine
and workload. Build a **time budget** for one unit (wall and resource time).
If parts don't sum to the total, find the gap first — usually waiting on
locks, pools, round trips or GC.

## Step 3 — Ceilings

Per large budget item, floor = minimum necessary work (bytes, round trips,
compute) ÷ hardware rate. Rough rates; measure (`fio`, `iperf3`, a tight
loop) when a decision depends on it:

| Operation | Rough cost |
| --- | --- |
| Main-memory access | ~100 ns |
| Sequential memory read | ~10 GB/s per core |
| NVMe random / sequential read | ~10–100 µs / ~2–7 GB/s |
| Same-DC round trip | ~0.5 ms |
| Cross-region round trip | ~50–150 ms |

Amdahl: speeding share `p` by `s` gives `1 / ((1 − p) + p / s)`; 100x needs
everything untouched under 1% of today's time. Report ceiling = today ÷
floor, per item and overall.

## Step 4 — Challenge every cost

Ask in order; earlier answers give bigger multipliers:

1. **Needed at all?** Unread results, recomputation, double validation,
   unused serialization or logging, polling where events exist.
2. **On this path, now?** Precompute, defer, move off the request path,
   cache (with a stated invalidation rule).
3. **N times?** Batch N+1s, bulk per-item work, merge round trips, parse once.
4. **Right algorithm or index?** Quadratic loops, missing indexes, full
   scans, wrong data structure.
5. **Right representation?** Copies, allocations, text vs binary, row vs
   column, payload size.
6. **Waiting overlapped?** Concurrency, pipelining, pooling, contention —
   with a stated race argument.
7. **Right platform?** Runtime, engine, protocol — only when 1–6 leave it as
   the ceiling.

Gains multiply only across independent costs. Prove the biggest claims
cheaply with a micro-benchmark or prototype in `.perf-100x/`.

## Step 5 — Propose, then stop

```markdown
**Today:** 850 req/s at p99 220 ms (8 vCPU). **Ceiling:** ~40k req/s
(bounded by …). **Reachable:** ~9k req/s (10x), medium confidence.

| Cost | Share of time | Floor | Headroom |
| --- | --- | --- | --- |

| # | Change | Evidence | Est. gain | Effort | Risk / trade | Validation |
| --- | --- | --- | --- | --- | --- | --- |
```

Rank by gain ÷ effort. Per item: evidence (`file:line`, profile, plan), why
behavior is identical (ordering, rounding, errors, timeouts), validation
(command, workload, pass threshold, output equivalence) and rollback. End
with **not worth doing** and **unknowns** (and how to measure them). Wait for
the user to approve specific items.

## Step 6 — Implement approved items

Clean tree (else stop and ask); branch `perf/<short-name>` from HEAD. Per
item: re-run the baseline benchmark, change, run lint, typecheck, tests and
an output-equivalence check (same inputs → same outputs, order and errors
included), benchmark again. Keep it only if the gain reproduces and every
check passes, else revert and say why. One commit per item as
`perf: <what>`. Never push.

Report measured vs estimated gain per item and the new overall number vs the
ceiling.
