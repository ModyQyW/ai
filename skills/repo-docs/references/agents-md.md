# AGENTS.md — for AI coding agents

Plain Markdown for agents, per agents.md: dense facts — commands,
conventions, gotchas; no marketing, badges or user install. Keep a line only
if an agent would otherwise get it wrong or waste turns finding it. Facts come
from the manifest, tsconfig, workflows and src; spot-check behavioral claims
in the code — an invented invariant misleads every future agent.

## Create

Root file, headings in the file's language:

1. `# <project>` + 1–2 sentences on what it is.
2. `## Project` — language/runtime and strictness; how versions are pinned
   (consumer-facing `engines` vs dev-only `devEngines`/`.node-version` when
   both exist); toolchain with exact versions; entry points and output
   formats; peer deps (note `catalog:`); workspace shape. Projects: runtime
   services and env var names pointing at `.env.example`, never secrets.
3. `## Commands` — one bash block, one line per real script with a comment on
   what it produces; cross-dir variants (`pnpm -C playground …`); dev-server,
   e2e and deploy scripts when they exist.
4. `## Architecture` — module → role table for every source file worth naming,
   plus subsections for tricky parts: build-time transforms, global side
   effects, invariants ("response `headers` is `{}`"), optional-dependency
   fallbacks. The most valuable section.
5. `## Conventions` — lint and committed editor settings, comment language,
   test patterns (how the environment is faked, snapshots), guards on
   undocumented internals, branch/commit rules, version coupling to a host
   library.

**Subdirectory files** — only where root + that file beats root alone:

- Every workspace member with its own manifest (package, app, service).
- A manifest-less module agents edit (`src/server`, a worker) whose
  architecture or gotchas differ for real. More code under the same
  conventions doesn't qualify.

Sub files hold only deltas from root; a module without its own commands
points to root `## Commands`. None for playgrounds, fixtures, tests,
generated output, docs.

## Check

1. Commands match the manifest.
2. Versions and pins match (`.node-version`, `packageManager`, `devEngines`,
   peer ranges).
3. The architecture table matches the tree.
4. Behavioral claims still hold in src.
5. Every workspace member has a file; each module file still has real deltas;
   playgrounds, fixtures and generated dirs have none.
6. No secrets, tokens or absolute personal paths.
7. A real (non-symlink) CLAUDE.md that drifted is reported, not edited.
8. Language matches the existing AGENTS.md.
