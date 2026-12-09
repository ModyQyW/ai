---
name: perf-100x
description: Find a system's true performance ceiling from first principles and propose order-of-magnitude (10–100x) gains in throughput, latency, capacity, startup, memory or cost per unit — without more resources and without losing functionality, correctness, stability or maintainability. Measures before guessing (production metrics, profiles, benchmarks), computes the hardware floor for every hot path, and questions whether each piece of work needs to happen at all. Read-only by default — ends with an evidence-based proposal (estimated gain, effort, risk, validation method per item) and implements only the items the user approves, each proven by a before/after benchmark. Use when the user asks to make something 10x/100x faster, find performance limits or bottlenecks, scale without more hardware, do a first-principles performance review, 性能提升 100 倍, 找性能瓶颈, 性能极限, or runs /perf-100x. Not for one slow regression or a single bug (use diagnosing-bugs).
metadata:
  source: "https://x.com/poteto/status/2126754224843473374"
---

# perf-100x

Find how far the named capability is from its physical ceiling, and the
cheapest changes that close the gap.

**100x is a question, not a promise.** The deliverable is the measured gap
between today's number and the ceiling. If the ceiling is 4x away, the answer
is "4x is the maximum, here is how to get 3.5x" — never stretch estimates to
reach 100x.

Fixed constraints for every proposal: same or fewer resources (CPU, memory,
machines, money), identical observable behavior, no new failure modes, code a
maintainer can still follow. An item that trades any of these is marked as
such, never hidden.

## Step 0 — Pin down the metric

1. **Capability:** if the user named no concrete capability ("make it faster"),
   infer it from the system — request server → throughput at a p99 latency
   target; CLI or build → wall time; batch/ETL → records per second; UI →
   interaction and load time — and state the assumption. Ask only when two
   readings lead to different work.
2. **Define the measurement:** metric and unit, the workload (realistic input
   mix and sizes, taken from production data shapes where possible), the
   environment and resource budget, and today's number.
3. **Read-only until approval:** no edits to tracked files and no commits
   before Step 6. Profilers, benchmarks and prototypes may run locally; keep
   scratch work in `.perf-100x/` at the repo root (add it to
   `.git/info/exclude`). Production is read-only: metrics, logs, traces,
   `EXPLAIN` — never load tests or writes against it.

## Step 1 — Map the work

Trace one unit of work (a request, a job, a build) from entry to exit. For
each hop — CPU compute, memory, disk, network, database, cache, queue,
external API — record what it does, how many times per unit (fan-out, N+1),
and whether hops run serially or overlap. Note the decisions that set the
ceiling: runtime, data format, storage engine, protocol, per-item vs batch
processing, synchronous call chains.

## Step 2 — Measure the real thing

Evidence, strongest first: production runtime data (APM traces, slow-query
logs, p50/p99, saturation of CPU, memory, IO, connection pools) → profiles of
a realistic local workload → benchmarks → reading code. A claim backed only by
reading code is labelled as such.

| Need | Tools (check current docs before use) |
| --- | --- |
| CPU / wall profile | Go `pprof` + `go tool trace`; Node `--cpu-prof`, `0x`; Python `py-spy`, `scalene`; JVM async-profiler, JFR; PHP SPX, Xdebug profiler, Blackfire; native `perf`, `samply` |
| Off-CPU / waiting | Go block and mutex profiles; eBPF `offcputime`; tracing spans |
| Database | `EXPLAIN ANALYZE`, `pg_stat_statements`, MySQL slow log + `performance_schema`, ORM query logs with counts |
| Load / timing | `k6`, `wrk2`, `oha` (HTTP); `hyperfine` (CLI); the stack's benchmark harness |
| Browser | DevTools Performance panel, Lighthouse |

- Warm up, run each benchmark 3+ times, report the median and the spread.
  Compare only runs on the same machine and workload.
- Build a **time budget** for one unit: where 100% of its wall time goes,
  and where the resource time goes. If the parts don't add up to the total,
  find the gap before continuing — unaccounted time is usually waiting
  (locks, pools, round trips, GC).

## Step 3 — Compute the ceilings

For each large item in the budget, compute the floor: the minimum work that
must happen (bytes read and written, round trips, compute steps) divided by
the hardware rate. Order-of-magnitude rates for sanity checks — measure on the
target machine when a decision depends on it (`fio`, `iperf3`, a minimal
loop):

| Operation | Rough cost |
| --- | --- |
| Main-memory access | ~100 ns |
| Sequential memory read | ~10 GB/s per core |
| NVMe random read / sequential read | ~10–100 µs / ~2–7 GB/s |
| Same-datacenter round trip | ~0.5 ms |
| Cross-region round trip | ~50–150 ms |

Then bound the whole: speeding up a part that takes share `p` of the time by
`s` gives `1 / ((1 − p) + p / s)` overall (Amdahl's law). 100x overall needs
everything left untouched to be under 1% of today's time. Report ceiling =
today ÷ floor, per item and overall.

## Step 4 — Challenge every cost

For each cost in the budget, ask in this order — the earlier questions give
the bigger multipliers:

1. **Does it need to happen at all?** Results nobody reads, identical work
   recomputed, validation done twice, serialization or logging no consumer
   uses, polling where an event exists.
2. **Does it need to happen on this path, now?** Precompute, move off the
   request path, defer, cache — every cache needs a stated invalidation rule.
3. **Does it need to happen N times?** N+1 queries → one batch, per-item →
   bulk, chatty round trips → one, repeated parsing → parse once.
4. **Is the algorithm or index right?** Quadratic loops, missing or unused
   indexes, full scans, wrong data structure.
5. **Is the representation right?** Copies, allocations, text vs binary
   formats, row vs column layout, payload size.
6. **Is waiting overlapped?** Concurrency, pipelining, pooling, lock
   contention — every concurrency change needs a stated race argument.
7. **Is the platform right?** Runtime, storage engine, protocol,
   architecture. Only when 1–6 leave it as the ceiling; it costs the most.

Gains multiply only across independent costs; two fixes to the same cost
don't stack. Prove the biggest claims cheaply before proposing them: a
micro-benchmark or throwaway prototype in `.perf-100x/` that shows the floor
is reachable ("the batched query returns 10k rows in 12 ms").

## Step 5 — Proposal, then stop

```markdown
**Today:** 850 req/s at p99 220 ms (8 vCPU). **Ceiling:** ~40k req/s
(bounded by …). **Reachable with the proposals below:** ~9k req/s (10x),
medium confidence.

| Cost | Share of time | Floor | Headroom |
| --- | --- | --- | --- |

| # | Change | Evidence | Est. gain | Effort | Risk / what it trades | Validation |
| --- | --- | --- | --- | --- | --- | --- |
```

Rank by gain ÷ effort. Then, per item: the evidence (`file:line`, profile,
query plan), why behavior stays identical (ordering, rounding, error paths,
timeouts), the validation (benchmark command, workload, pass threshold, output
equivalence check), and rollback. Close with **not worth doing** (looks slow,
isn't on the critical path) and **unknowns** (what you couldn't measure and
how to measure it).

Wait for the user to approve specific items.

## Step 6 — Implement approved items

One item at a time, on a branch `perf/<short-name>` from HEAD (clean tree
first; if it isn't, stop and ask):

1. Re-run the baseline benchmark.
2. Make the change.
3. Run lint, typecheck and tests, plus an output-equivalence check against
   the baseline (same inputs → same outputs, including order and errors).
4. Benchmark again on the same machine and workload.
5. Keep the change only if the gain reproduces and every check passes;
   otherwise revert and report why. Commit each kept item on its own as
   `perf: <what>`. Never push.

Report measured vs estimated gain per item, and the new overall number
against the Step 3 ceiling.
