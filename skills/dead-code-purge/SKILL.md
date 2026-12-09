---
name: dead-code-purge
description: Find and delete everything in a codebase that has no live path from a real entry point — dead code, unused dependencies, flags that never change, duplicate helpers, unused config, assets and i18n strings — using whole-program reachability (the way a linker drops unused code). Records test and output baselines first, proves behavior is unchanged after every deletion, aims for a 15%+ cut, and ends with a before/after table plus a keep-list of things that look dead but must stay. Use when the user asks to remove dead code, prune unused dependencies, shrink or slim the codebase, delete unused files/exports/assets, 清理死代码, 删除无用代码, 精简代码库, or runs /dead-code-purge. Not for reviewing a single diff or for refactors that change behavior.
metadata:
  source: "https://x.com/chenchengpro/status/2129906800980041948"
---

# dead-code-purge

Delete everything with no live path from a real entry point, prove nothing
observable changed, and report the cut.

**Target: remove at least 15% of the code.** The target never outranks proof:
a deletion that can't be proven safe stays, even if that leaves you short.
When you end below 15%, say why and give the number you reached.

## Step 0 — Preconditions

1. The working tree must be clean (`git status --porcelain` empty). If it
   isn't, stop and ask — the user's uncommitted work must not mix with
   deletions.
2. Create a branch `chore/dead-code-purge` from the current HEAD. Each verified
   batch becomes one commit on it, so any batch reverts on its own. Never push.
3. Find the project's commands — install, build, lint, typecheck, test, run —
   from package scripts, Makefile, CI config, `AGENTS.md`/`CLAUDE.md`. Install
   dependencies and make the build and tests run before anything else. If the
   suite is already red, record which tests fail; they are the baseline, not
   your problem to fix.

## Step 1 — Baseline (before any deletion)

Write everything to `.dead-code-purge/` at the repo root (add it to
`.git/info/exclude`, not `.gitignore`).

- **Tests:** run the full suite **twice** and record the result per test ID
  (JUnit XML, `--json`, or the runner's verbose list), not just counts. A test
  whose result differs between the two runs is flaky: list it and exclude it
  from the comparison.
- **Outputs:** record what the program actually produces for real inputs —
  CLI output for representative commands, HTTP responses for each route the
  tests or fixtures exercise, rendered pages, generated files, public API
  surface (`.d.ts` emit, `go doc`, exported symbol list). Strip timestamps,
  random IDs and absolute paths before saving so diffs show only real change.
- **Static checks:** lint and typecheck output.
- **Metrics:** for the final table.
  - *Lines:* code lines of tracked source, measured with `tokei` or `cloc` if
    installed, else `git ls-files | xargs wc -l`. Exclude lockfiles, vendored,
    generated and minified files. State the method in the report and use the
    same method after.
  - *Files:* tracked files under the same exclusions.
  - *Dependencies:* direct dependencies in each manifest, runtime and dev
    counted separately.
  - *Build size:* the size of every shipped artifact (bundle, binary, image
    layer, wheel, jar). If the project has no build, write "n/a".

## Step 2 — Map the entry points

Reachability is only as good as its roots. List every way code gets run, with
the file that proves it:

- `main`/`bin`, package `exports`/`main`/`module`, CLI commands and scripts in
  the manifest, `Dockerfile` `CMD`/`ENTRYPOINT`, Procfile, cron and queue
  workers, CI jobs, serverless handlers.
- Framework conventions that load code by name or path: routes, controllers,
  pages/app directories, migrations, seeders, commands, event listeners,
  service providers, DI containers, plugin registries, Storybook stories,
  test files.
- Dynamic loading: string-keyed lookups, `import()`/`require` with
  expressions, reflection, `getattr`, serializers, templates referencing
  helpers, config files naming classes.
- Outside callers you can't see: a library's published API, webhooks, other
  repos importing this one, values set in production config or a remote flag
  service.

If an entry point's existence can only be inferred, treat it as live.

## Step 3 — Compute reachability

Start from the roots and mark what they transitively reference; everything
unmarked is a candidate. Prefer a real whole-program tool for the language,
then confirm each candidate with a full-repo text search (including config,
templates, docs that ship, and scripts) for its name, path and any
string-built form of it. Check each tool's current docs before running it.

| Stack | Whole-program tools |
| --- | --- |
| JS / TS | `knip` (unused files, exports, dependencies, binaries) |
| Go | `deadcode` (golang.org/x/tools/cmd/deadcode, reachability from `main`), `staticcheck` U1000 |
| Rust | compiler `dead_code` warnings, `cargo-udeps` / `cargo-machete` |
| Python | `vulture`, `deptry` (dependencies) |
| PHP | `shipmonk/dead-code-detector` (PHPStan), `composer-unused` |
| JVM / Android | R8/ProGuard `-printusage`, Android lint `UnusedResources` |
| C / C++ | `-ffunction-sections -fdata-sections -Wl,--gc-sections -Wl,--print-gc-sections` |
| Swift | `periphery` |

Cover each category:

- **Code:** unreachable files, exports, functions, classes, branches, types.
- **Dependencies:** listed in a manifest but never imported, and not needed
  by a config file, a build plugin, a CLI in scripts, or as a peer/type
  dependency.
- **Flags that never change:** a flag, env var or setting whose value is the
  same in every environment and every source (all `.env*` files, deploy
  config, CI, defaults). Inline the constant and delete the dead branch. If
  any source is out of your sight (remote flag service, production config),
  it stays.
- **Duplicate helpers:** two helpers that do the same thing. Merge only when
  their behavior is identical on every input their callers pass, including
  edge cases (null, empty, error paths). Keep the one with more callers,
  repoint the rest, delete the other.
- **Config, assets and strings:** config keys nobody reads, images/fonts/
  styles never referenced, i18n keys never looked up (watch for keys built
  from variables).
- **Tests of dead code:** they die with the code. List them — they leave the
  baseline comparison on purpose, and the report must say so.

Deleting one layer exposes the next; repeat this step until a pass finds
nothing new.

## Step 4 — Delete and verify, one unit at a time

Order: leaves first — unused files, then unused exports and symbols, then
dependencies, then flags, duplicates, config, assets and strings.

A **unit** is one coherent deletion: one file, one symbol and its private
helpers, one dependency, one flag, one merged duplicate. For each unit:

1. Delete it (dependencies through the package manager so the lockfile
   regenerates; never hand-edit a lockfile).
2. Run the fast checks: build, typecheck, lint, and the tests that touch the
   affected module. Any new failure reverts the unit and puts it on the
   keep-list with the error as the reason.

Every 10–20 units, and at the end, run the full comparison: full test suite
and every recorded output, diffed against the baseline. Expected differences
are only tests you deleted with dead code. Anything else means a unit in the
batch was live: bisect the batch, revert the culprit, add it to the
keep-list. Commit each batch that passes as `chore: remove unused <what>`.

Never edit a test or a recorded output to make a comparison pass.

## Step 5 — Report

Re-measure with the Step 1 methods, then report:

```markdown
| Metric | Before | After | Change |
| --- | --- | --- | --- |
| Code lines | 48,210 | 39,870 | −8,340 (−17.3%) |
| Files | 612 | 521 | −91 |
| Dependencies (runtime / dev) | 41 / 63 | 33 / 55 | −8 / −8 |
| Build size | 2.41 MB | 1.98 MB | −0.43 MB (−17.8%) |
```

Then:

1. **Result vs target:** the code-line cut as a percentage. Below 15%, say
   why — what share of candidates landed on the keep-list and for which
   reasons, or that the codebase simply has little dead code.
2. **Behavior proof:** baseline vs final test results and output diffs —
   identical apart from the listed deleted tests and excluded flaky tests.
3. **Keep-list:** everything that looks dead but stays, one line each with the
   reason (public API, loaded by framework convention or reflection, flag set
   outside the repo, deletion broke check X, duplicate differs on input Y).
4. **Commits:** the branch name and the commit hashes, one per batch.
