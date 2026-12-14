---
name: quality-review
description: Audit the repo's current code for bugs, security and data-loss risks, failures under real load, untested risky logic, slow paths and code that should not exist. Read-only; ends with a ranked, numbered report. Use to audit or quality-review a repo or folder, find bloat or over-engineering, 审计代码库, or /quality-review. For a diff, branch or PR, use code-review.
---

# quality-review

Audit the code as it stands now, like the developer who just inherited it
and will be paged when it breaks. Priority: correct, safe, holds under load,
tested, fast, lean. **Read-only:** report, change no code.

## Step 1 — Map

- **Scope:** the folder, package or files the user names; otherwise the
  whole repo. Read the working tree, uncommitted changes included. The
  subject is the code, not a diff: judge every line the same, new or old.
- **Read first:** the README, build and deploy config, dependencies, entry
  points (main, routes, handlers, jobs, CLI commands) and tests.
- **Trace the main flows end to end:** where data comes in, what is stored,
  what goes out. Read those paths fully, with every caller of a function
  you doubt and what it calls.
- **Intent:** the README, docs, specs and ADRs define what "correct" means.
- **Load:** find the expected load in the repo (one person running a script,
  or many users and processes) and judge against it.
- **Big repo:** go deep where a mistake costs most — user input, money,
  auth, data writes, background jobs, shared state — not file by file. Say
  what you skipped.

When the scope is too big for one pass and subagents are available, split it
by area. Their findings are claims: put each through Step 3 yourself.

## Step 2 — Look for

1. **Bug:** wrong result, crash, missed edge case (empty, zero, last item,
   rounding, time zones), behavior that contradicts the docs or spec,
   callers that disagree with what a function returns, a fix in one caller
   while the shared function stays broken, one rule applied two ways. At
   every limit, try the values just below and just above it.
2. **Risk:** injection, weak randomness, secrets, unchecked user input;
   swallowed errors, writes in the wrong order, missing transactions.
3. **Scale:** check-then-write races, work repeated by every process, memory
   that only grows, a query per item, quadratic loops on big input,
   per-process state that must be shared.
4. **Missing test:** risky logic (a branch, a parser, money, security, data
   writes) with no test that fails when it breaks. One good test, not
   coverage.
5. **Speed:** big slowdowns are problems; small wins are suggestions.
6. **Lean:** dead code and unused options, flags and config; two helpers
   doing the same job; a helper the standard library or platform already
   has; a dependency for a few lines; an abstraction with one
   implementation; near-copies that must change together; a function doing
   unrelated jobs (split by job, never by length).

## Step 3 — Verify

- Every finding needs a concrete case: this input or situation leads to this
  wrong result. No case, no finding.
- Re-read the lines: the caller exists, the value can really be empty.
  Before calling code unused, search the whole tree — tests, fixtures,
  config, and string-built or dynamic references.
- A documented shortcut that names its limit is a decision, not a finding,
  unless the expected load already crosses that limit.
- Propose the smallest fix; prefer one that deletes code. No style taste, no
  "consider", no vague worries.

## Step 4 — Report

Short sentences and everyday words; explain a technical term on first use.

1. What the repo does, in two or three sentences, and the load assumed.
2. Findings numbered across three groups, so the user can say "fix 2 and
   5"; skip empty groups. At most 20 — say how many smaller ones were left
   out.
   - **Must fix:** bug, security, data loss, breaks at the expected load.
   - **Should fix:** risky code without a test, real slowness, duplication,
     code that should not exist.
   - **Nice to have:** small speed-ups, shorter forms.
3. Per finding: a bold title with `file:line`, then **What this is**,
   **Problem** (the concrete case), **Fix**, **If we skip it** — one or two
   sentences each.
4. End with `Verdict:` (healthy, or what to fix first), `Lean:` (lines and
   dependencies that could go) when there are lean findings, and
   `Not checked:` (what you did not read or could not run).

Nothing found: say what the repo does, that it is healthy, and what you
checked.
