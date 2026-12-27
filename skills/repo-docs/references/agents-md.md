# AGENTS.md

Gotchas and judgment calls for coding agents; no marketing, badges or user install. It loads on every turn, so a line stays only when all three hold:

- An agent would get it wrong, or waste turns, without it.
- It is not one step away in the manifest, config, types or tree. Point to the file instead of copying it: copies drift.
- No tool the repo already runs enforces it. A rule that a check could enforce but doesn't yet stays, and goes in the handoff as a candidate for agent-docs-prune.

Verify every behavioral claim in the code: an invented invariant misleads every future agent. When checking an existing file, report each line that fails the test as removable.

Sections, each left out when nothing passes the test:

- `# <project>` — one or two sentences on what it is.
- `## Project` — what the manifest doesn't show: which version pin wins (by file name, not number), version coupling to a host library, services dev needs, `.env.example` as the list of env vars.
- `## Commands` — only what `scripts` can't show: required order, directory, flags or env, how to run a single test file. Never a line per script.
- `## Architecture` — the most valuable section, tricky parts only: build-time transforms, global side effects, invariants, optional-dependency fallbacks, misleading module names. No file-by-file table.
- `## Conventions` — rules no tool enforces: comment language, test patterns, guards on undocumented internals, branch and commit rules without a hook.

Add a subdirectory AGENTS.md only for a workspace member or module whose architecture or gotchas really differ, and write only its differences from the root. Playgrounds, fixtures, tests, generated output and docs get none.
