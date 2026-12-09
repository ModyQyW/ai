---
name: dead-code-purge
description: Find and delete everything with no live path from a real entry point — dead code, unused dependencies, flags that never change, duplicate helpers, unused config, assets and i18n strings — using whole-program reachability. Records test and output baselines, proves behavior is unchanged after every deletion, aims for a 15%+ cut, and ends with a before/after table plus a keep-list. Use when the user asks to remove dead code, prune unused dependencies, shrink or slim the codebase, delete unused files/exports/assets, 清理死代码, 删除无用代码, 精简代码库, or runs /dead-code-purge. Not for reviewing a single diff or for behavior-changing refactors.
metadata:
  source: "https://x.com/chenchengpro/status/2129906800980041948"
---

# dead-code-purge

Delete everything with no live path from a real entry point, prove nothing
observable changed, and report the cut. **Target: 15%+ of code lines** — but
proof outranks the target. An unprovable deletion stays; if you end below
15%, give the number and why.

## Step 0 — Setup

1. Clean tree (`git status --porcelain` empty), else stop and ask. Branch
   `chore/dead-code-purge` from HEAD; one commit per verified batch. Never
   push.
2. Find install, build, lint, typecheck, test and run commands (package
   scripts, Makefile, CI, `AGENTS.md`). Make build and tests run. Tests
   already failing are the baseline, not yours to fix.

## Step 1 — Baseline

Save to `.dead-code-purge/` (add to `.git/info/exclude`):

- **Tests:** full suite twice, results per test ID. Tests that differ between
  runs are flaky: list and exclude them from comparison.
- **Outputs:** real program output — CLI output for representative commands,
  HTTP responses for routes the tests or fixtures hit, rendered pages,
  generated files, public API surface (`.d.ts`, `go doc`, exported symbols).
  Strip timestamps, random IDs and absolute paths.
- **Static checks:** lint and typecheck output.
- **Metrics:** code lines (`tokei`/`cloc`, else `git ls-files | xargs wc -l`;
  exclude lockfiles, vendored, generated, minified), files, direct
  dependencies (runtime and dev apart), size of every shipped artifact ("n/a"
  without a build). Use the same method after.

## Step 2 — Entry points

List every way code runs, with the file that proves it:

- `main`/`bin`, manifest `exports`/`main`/scripts, Dockerfile `CMD`,
  Procfile, cron and queue workers, CI jobs, serverless handlers.
- Framework conventions: routes, controllers, pages, migrations, seeders,
  commands, listeners, providers, DI containers, plugin registries, stories,
  test files.
- Dynamic loading: string-keyed lookups, computed `import()`/`require`,
  reflection, `getattr`, serializers, templates, config naming classes.
- Unseen callers: published API, webhooks, other repos, production config, a
  remote flag service.

An entry point you can only infer is live.

## Step 3 — Reachability

Mark everything the roots transitively reach; the rest are candidates. Use a
whole-program tool (check its current docs), then confirm each candidate with
a full-repo text search for its name, path and string-built forms — config,
templates, shipped docs and scripts included.

| Stack | Tools |
| --- | --- |
| JS / TS | `knip` |
| Go | `deadcode` (golang.org/x/tools), `staticcheck` U1000 |
| Rust | `dead_code` warnings, `cargo-udeps` / `cargo-machete` |
| Python | `vulture`, `deptry` |
| PHP | `shipmonk/dead-code-detector`, `composer-unused` |
| JVM / Android | R8/ProGuard `-printusage`, lint `UnusedResources` |
| C / C++ | `-ffunction-sections -fdata-sections -Wl,--gc-sections,--print-gc-sections` |
| Swift | `periphery` |

Categories:

- **Code:** files, exports, functions, classes, branches, types.
- **Dependencies:** never imported and not needed by config, a build plugin,
  a CLI in scripts, or as a peer/type dependency.
- **Constant flags:** same value in every source (`.env*`, deploy config, CI,
  defaults) → inline it, delete the dead branch. Any source out of sight
  (remote flags, production config) → it stays.
- **Duplicate helpers:** merge only if behavior is identical on every input
  callers pass, edge cases included. Keep the one with more callers.
- **Config, assets, strings:** unread keys, unreferenced files, unused i18n
  keys (watch for keys built from variables).
- **Tests of dead code** die with it; list them for the report.

Repeat until a pass finds nothing new — each deletion exposes the next layer.

## Step 4 — Delete and verify

Leaves first: files, then exports and symbols, dependencies, flags,
duplicates, config, assets, strings. One unit at a time (a file, a symbol and
its private helpers, a dependency, a flag, a merged duplicate):

1. Delete it; dependencies go through the package manager, never a
   hand-edited lockfile.
2. Run build, typecheck, lint and the affected module's tests. Any new
   failure → revert, keep-list it with the error.

Every 10–20 units and at the end, run the full suite and every recorded
output against the baseline. Only tests deleted with dead code may differ;
anything else → bisect the batch, revert the culprit, keep-list it. Commit
each passing batch as `chore: remove unused <what>`. Never edit a test or
recorded output to make a comparison pass.

## Step 5 — Report

```markdown
| Metric | Before | After | Change |
| --- | --- | --- | --- |
| Code lines | 48,210 | 39,870 | −8,340 (−17.3%) |
| Files | 612 | 521 | −91 |
| Dependencies (runtime / dev) | 41 / 63 | 33 / 55 | −8 / −8 |
| Build size | 2.41 MB | 1.98 MB | −0.43 MB (−17.8%) |
```

1. **Result vs target**, with the line-count method. Below 15%: why (keep-list
   share and reasons, or little dead code).
2. **Behavior proof:** test and output diffs vs baseline — identical except
   listed deleted and flaky tests.
3. **Keep-list:** each look-dead survivor with its reason.
4. **Commits:** branch and hashes.
