# AGENTS.md — for AI coding agents

Plain Markdown for agents, per agents.md: gotchas and judgment calls; no
marketing, badges or user install. It loads on every turn, so a line stays
only when all three hold:

- An agent would get it wrong, or waste turns, without it.
- It is not one step away in the manifest, config, types or tree. Point to
  the file instead of copying its contents: copies drift.
- No tool the repo already runs (linter, formatter, compiler, hook) enforces
  it.

A rule that a lint, type or test could enforce but doesn't yet is written
down and listed in the handoff as a candidate for agent-docs-prune. Spot-check
behavioral claims in the code — an invented invariant misleads every future
agent.

## Create

Root file, headings in the file's language. Leave out a section with nothing
that passes the test above:

1. `# <project>` + 1–2 sentences on what it is.
2. `## Project` — what the manifest doesn't say at a glance: which pin wins
   when two exist (consumer-facing `engines` vs dev-only `devEngines` /
   `.node-version`) by file name, not by number; version coupling to a host
   library; `catalog:` peer deps; a workspace shape the globs don't explain.
   Projects: the runtime services dev needs, and `.env.example` as the list
   of env vars, never secrets.
3. `## Commands` — only what `scripts` can't show: required order (build
   before playground), the directory to run from (`pnpm -C playground …`),
   flags or env a script needs, how to run a single test file. Never a line
   per script.
4. `## Architecture` — the tricky parts only: build-time transforms, global
   side effects, invariants ("response `headers` is `{}`"),
   optional-dependency fallbacks, a module whose name misleads. No
   file-by-file table. The most valuable section.
5. `## Conventions` — rules no tool enforces: comment language, test patterns
   (how the environment is faked, snapshots), guards on undocumented
   internals, branch and commit rules without a hook behind them.

**Subdirectory files** — only where root + that file beats root alone: a
workspace member or a manifest-less module agents edit (`src/server`, a
worker) whose architecture or gotchas differ for real. More code under the
same conventions doesn't qualify. They hold only deltas from root. None for
playgrounds, fixtures, tests, generated output, docs.

## Check

The check script covers commands, local links, personal absolute paths and a
drifted CLAUDE.md. By hand:

1. Behavioral claims still hold in src.
2. Any version or path quoted matches its pin file or the tree.
3. No line restates the manifest, config or tree, or a rule a configured tool
   enforces; report each as removable.
4. Each subdirectory file still has real deltas; playgrounds, fixtures and
   generated dirs have none.
5. No secrets or tokens.
6. Language matches the existing AGENTS.md.
