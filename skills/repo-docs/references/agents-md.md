# AGENTS.md — for AI coding agents

Audience: the agent, not a human. Per agents.md: plain Markdown, no required
schema — contents are whatever a new teammate needs: build/test commands,
conventions, gotchas. Agents read the nearest AGENTS.md up the tree and the
user's chat overrides it. So: dense and factual, no marketing, no badges, no
install-for-users. The test for every line — a coding agent in this repo
would otherwise get it wrong or waste turns discovering it.

Location: repo root, plus one per workspace member and per distinct project
module (see Subdirectory AGENTS.md). CLAUDE.md is never generated or synced —
Claude Code reads AGENTS.md directly; leave any existing CLAUDE.md alone.

## Create

Root structure — headings in the file's language:

1. `# <project>` + 1–2 sentences: what it is, the trick it performs.
2. `## Project` — bullets: language/runtime (strictness, and the pinning
   mechanics — including consumer-facing vs dev-only distinction when real,
   e.g. `engines` published vs `devEngines`/`.node-version` dev-only),
   toolchain (build / test / mock / lint / package manager with exact
   versions and how each is pinned), package entry points and output
   formats, peer deps (noting `catalog:` sourcing), workspace shape. For a
   project: runtime services (DB, cache) and required env — names only,
   pointing at `.env.example`; secrets never.
3. `## Commands` — one fenced bash block, one line per real script with a
   trailing comment saying what it produces; include cross-dir variants
   (`pnpm -C playground …`); app projects add dev-server / e2e / deploy
   scripts when they exist.
4. `## Architecture` — module → role table covering every source file worth
   naming, plus subsections for genuinely tricky subsystems: build-time
   transforms, global side effects, invariants ("response `headers` is
   `{}`"), optional-dependency degradation. Highest-value section — facts an
   agent can't get from types alone.
5. `## Conventions` — lint setup incl. committed editor settings, comment
   language, testing patterns (how the environment is faked, snapshot
   preference), import guards for undocumented internals, branch/commit
   conventions, version coupling to a host library.

Facts only from `package.json`, tsconfig, workflows, and src. Spot-check
behavioral claims against the code before writing them — an invented
invariant in AGENTS.md actively misleads every future agent.

**Subdirectory AGENTS.md** — place one wherever an agent working only in that
subtree, reading root + that file, would do meaningfully better than reading
root alone. Two cases earn one:

- **A workspace member with its own manifest** — a published package, an app,
  or a service (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, …).
  Its build/test commands and entry points differ from root, so it always
  gets one.
- **A project module without its own manifest** — a subsystem an agent
  actually edits (`src/server`, a worker, a large feature dir) whose local
  architecture, patterns, or gotchas the root file can't carry without
  bloating. Give it one only when those deltas are real: a dir that just holds
  more code under the same root conventions does not earn one — a near-empty
  sub file only rots and misleads.

Each sub file covers only what differs from root; shared conventions stay at
root, because the nearest-file rule means a sub file needs only its deltas. A
module with no commands of its own points back to the root `## Commands`.
Playgrounds, fixtures, test dirs, generated output, docs: no file. A
single-package repo with no distinct submodule gets root only.

## Check

1. Commands match the manifest's scripts — drifted names are the #1 failure.
2. Versions and pins still match (`.node-version`, `packageManager`,
   `devEngines`, peer ranges).
3. The architecture table matches the actual tree — renamed, split, or
   deleted modules are findings.
4. Spot-check behavioral claims ("headers is `{}`", a default timeout)
   against src; stale claims actively mislead agents.
5. Subdir policy holds: every workspace member with its own manifest
   (package, app, service) has its own AGENTS.md, and each project module that
   carries one still has real deltas from root — a sub file that just restates
   root is a finding. Playgrounds, fixtures, and generated dirs have none.
6. No secrets, tokens, or absolute personal paths in the file.
7. If a real (non-symlink) CLAUDE.md exists and has drifted from AGENTS.md,
   report it — don't edit it.
8. Language matches the repo's existing AGENTS.md.
