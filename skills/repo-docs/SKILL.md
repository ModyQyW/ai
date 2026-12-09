---
name: repo-docs
description: Create or audit a repo's documentation trio — README.md, CONTRIBUTING.md, AGENTS.md — plus its banner.svg / logo.svg assets. All three by default, or just the one the user names. README covers every repo shape — single package, monorepo, VSCode extension, app/site/service, project monorepo — with npm/VSCode badges and jsDelivr vector assets. Keeps bilingual pairs (README.zh-CN.md) in sync. CONTRIBUTING.md onboards contributors (local dev, tests, commit/PR rules). AGENTS.md follows the agents.md convention for AI coding agents — repo root plus one per workspace member or distinct project module. Use whenever the user wants to write, create, check, audit, or improve any of these — 写/检查 README、写 CONTRIBUTING、参与贡献文档、写 AGENTS.md、给子包或模块写 AGENTS.md、给项目写文档、document this repo — or wants a repo banner / logo for its docs. Not for API-reference sites (typedoc), code docstrings, CHANGELOG, design docs / RFCs, or following an existing AGENTS.md — this skill authors README / CONTRIBUTING / AGENTS, it doesn't execute them.
---

# repo-docs

Create or audit a repo's documentation trio — README.md, CONTRIBUTING.md,
AGENTS.md — plus the repo's `banner.svg` / `logo.svg` assets. Two modes,
**create** and **check**; both start with Step 0. The per-file detail lives in
references you read once you know the shape:

- **README** — [references/readme.md](references/readme.md): assets, header/badge templates, body per repo shape, check list.
- **CONTRIBUTING** — [references/contributing.md](references/contributing.md): section order, check list.
- **AGENTS** — [references/agents-md.md](references/agents-md.md): root + subdir structure, check list.
- **uni-helper org repos only** — [references/uni-helper.md](references/uni-helper.md): badge-color overrides and their checks.

Templates in those files are generic — every fact must come from the repo
being documented. If a fact can't be sourced, leave the section out and say so
in the handoff.

## Shared rules (all three files)

- **Default: all three files.** Create generates all of them; check audits all
  of them. Only narrow to one when the user names it ("只检查 README", "just
  the CONTRIBUTING") — then read only that file's reference.
- **Language:** each file follows the language of the repo's existing docs;
  with none, follow the language of the user's request. The Simplified-Chinese
  headings in the references are the common case, not a mandate.
- **Bilingual pairs:** when the repo ships a locale sibling
  (`README.md` + `README.zh-CN.md`, `CONTRIBUTING.md` +
  `CONTRIBUTING.zh-CN.md`, also inside packages), the pair is one document
  in two languages. Create and fix both together: same sections in the same
  order, same commands, versions, and badges, each in its own language, with
  the repo's switch line near the top (e.g. `English |
  [简体中文](./README.zh-CN.md)` and `[English](./README.md) | 简体中文`).
  Start a new pair only when the user asks. AGENTS.md is never paired —
  agents need one file.
- **Check mode is read-only:** report findings first, apply fixes only when
  asked. Check reviews the files that exist; a missing file is a one-line
  handoff note ("not present — create mode generates it"), not a failed item.
- **File locations:** CONTRIBUTING.md and AGENTS.md at the repo root; AGENTS.md
  also gets one per workspace member (package, app, service) and per project
  module whose local rules differ enough from root to earn one (see its
  reference). Per the agents.md convention the nearest AGENTS.md to the edited
  code wins, and the user's chat instructions override any AGENTS.md.
- **CLAUDE.md is never generated or synced** — Claude Code reads AGENTS.md
  directly. Leave an existing CLAUDE.md (including a symlink to AGENTS.md)
  alone; if it's a real file that has drifted from AGENTS.md, report that in
  the handoff, don't edit it.

## Step 0 — classify the repo

Read the root manifest (`package.json`, `go.mod`, `pyproject.toml`, …) and any
workspace file (`pnpm-workspace.yaml`, `turbo.json`, …). Two axes decide
everything downstream — **published package vs project** decides the README's
content style, **single vs monorepo** decides where the content lives:

| Shape | Signature | README style |
| --- | --- | --- |
| Single npm package | Root `package.json` IS the published package — real `name`, `version`, `exports` | Root README is the full doc |
| Monorepo of published packages | Root `package.json` is `private: true` with a placeholder name; the workspace file globs `packages/*`; each package dir has its own `package.json` | Root README is a thin pointer; the main package's README carries full usage |
| VSCode extension | `package.json` has `publisher` + `engines.vscode` | Full doc + marketplace badge row |
| Project — app / site / service | Nothing published: the root builds and runs something (Astro/Next/Vite app, server, internal CLI) — `private: true`, or app-shaped scripts (`dev`/`build`/`preview`) with no `exports`/`files` for consumers | Root README is the full doc: what it is + how to run it; no registry badges |
| Project monorepo (incl. mixed) | Private root; workspace globs `apps/*` (often plus published `packages/*`); each app dir has its own manifest | Root README describes the whole project, how to run it, plus a unit index; each app dir gets its own README; published packages additionally get the package README treatment |

Decisive test for the first axis: would anyone install this from a package
registry? No → project. `private: true` alone proves nothing — a website can
ship without it, while the root of a lib monorepo almost always
has it.

**Gotcha: a workspace file does not mean monorepo.** A repo can ship
`pnpm-workspace.yaml` whose `packages:` lists only `playground` while the
published package sits at the root. Decide by where the published
`package.json` sits, never by the presence of a workspace file.

**Non-NPM repos** (Go, Python, Rust, …): same workflow, classified by the
equivalent manifest (`go.mod`, `pyproject.toml`, `Cargo.toml`, gemspec, …).
The npm-specific parts of the README header (npm badges, npm URLs) swap for
that registry's badges — crates.io, PyPI, and pkg.go.dev rows are in
[references/readme.md § Header block](references/readme.md#header-block).
Commands come from that ecosystem's task runner (`make`, `just`, `uv`,
`cargo`, …). The CONTRIBUTING and AGENTS.md rules are manifest-agnostic and
apply unchanged.

## Create mode

1. Which files: all three by default; only the ones the user names otherwise.
2. Classify the repo (Step 0).
3. Assets first: keep existing banner.svg / logo.svg untouched; only when
   missing or the user asks for a replacement, confirm style/content/colors
   and generate at the repo root — see
   [references/readme.md § Assets](references/readme.md#assets).
4. **Gather facts once, reuse across files:** `package.json` (`name`,
   `version`, `description`, `license`, `repository`, `funding`, `publisher`,
   `scripts`, `author`, `maintainers`, `packageManager`, `devEngines`), pin
   files (`.node-version`), LICENSE, src entry (exports, option interfaces),
   `.github/workflows` (CI matrix, release flow), docs-site URL, sibling
   repos, org CODE_OF_CONDUCT.md, and the existing README / CONTRIBUTING /
   AGENTS files.
5. Write each requested file from its reference: README (header block with
   verified URLs, then the body for the shape), CONTRIBUTING, AGENTS (root
   plus one per workspace member and per distinct project module). For a
   `uni-helper` org repo, apply
   [references/uni-helper.md](references/uni-helper.md) on top.
6. Every fact traces to a file — install names to `package.json`, API to src,
   license to LICENSE, commands to scripts. No invented compatibility tables,
   options, or version numbers. An unsourced fact means the section is left
   out, said so in the handoff.
7. Run each written file's check list (in its reference) before handing off.

## Check mode

Report findings first; apply fixes only when asked. Run the check list for
each requested file — all three by default, only the named ones otherwise:

- README — [references/readme.md § Check](references/readme.md#check)
- CONTRIBUTING — [references/contributing.md § Check](references/contributing.md#check)
- AGENTS — [references/agents-md.md § Check](references/agents-md.md#check)
- uni-helper org repos, additionally — [references/uni-helper.md § Check](references/uni-helper.md#check)

Across all three: script/command names must exist in the manifest (drifted
names are the #1 failure), quoted versions must match their pin files, and the
file's language must match the repo's existing docs. For each bilingual pair,
a section, command, version, or badge present in one file but missing or
different in the other is a finding, and both switch links must resolve.

## Handoff

Both modes end with a short report, not just the files. State:

- **What happened** — files written (create), or findings per file ordered by
  severity (check); check applies fixes only when asked.
- **Omitted sections** and why the fact wasn't sourceable — the reader may
  know a source you couldn't see.
- **Deferred items** needing a later action: jsDelivr asset URLs waiting on
  the first push (relative paths used meanwhile), assets still to generate, a
  real CLAUDE.md that has drifted from AGENTS.md (reported, never edited).
- **Anything needing the user** — a funding URL, a docs-site URL, an asset
  style decision.
