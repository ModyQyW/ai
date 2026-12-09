---
name: repo-docs
description: Create or audit a repo's documentation trio — README.md, CONTRIBUTING.md, AGENTS.md — plus banner.svg / logo.svg. All three by default, or just the one the user names. README covers every repo shape — single package, monorepo, VSCode extension, app/site/service, project monorepo — with registry badges and jsDelivr vector assets. Keeps bilingual pairs (README.zh-CN.md) in sync. AGENTS.md follows the agents.md convention — repo root plus one per workspace member or distinct module. Use whenever the user wants to write, create, check, audit, or improve any of these — 写/检查 README、写 CONTRIBUTING、参与贡献文档、写 AGENTS.md、给子包或模块写 AGENTS.md、给项目写文档、document this repo — or wants a repo banner / logo. Not for API-reference sites, docstrings, CHANGELOG, design docs, or following an existing AGENTS.md.
---

# repo-docs

Create or check README.md, CONTRIBUTING.md and AGENTS.md (all three unless the
user names one; then read only its reference), plus `banner.svg` /
`logo.svg`. Per-file detail and check lists:

- README — [references/readme.md](references/readme.md)
- CONTRIBUTING — [references/contributing.md](references/contributing.md)
- AGENTS — [references/agents-md.md](references/agents-md.md)
- `uni-helper` org repos, on top — [references/uni-helper.md](references/uni-helper.md)

## Rules

- **Every fact traces to a file:** names to the manifest, API to src, license
  to LICENSE, commands to scripts. No invented options, versions or
  compatibility tables. Unsourceable → leave the section out and say so.
- **Language:** follow the repo's existing docs, else the user's request.
- **Bilingual pairs** (`README.md` + `README.zh-CN.md`, also CONTRIBUTING,
  also in packages) are one document: same sections, order, commands,
  versions and badges, each with the switch line near the top
  (`English | [简体中文](./README.zh-CN.md)`). Start a pair only when asked.
  AGENTS.md is never paired.
- **Locations:** CONTRIBUTING.md and AGENTS.md at the root; AGENTS.md also per
  workspace member and per module whose rules differ enough from root. The
  nearest AGENTS.md wins; chat instructions override all.
- **CLAUDE.md:** never generate, sync or edit it. A real file that drifted
  from AGENTS.md is a handoff note.

## Step 0 — Classify

Read the root manifest and any workspace file. Published package vs project
sets the README style; single vs monorepo sets where content lives.

| Shape | Signature | README |
| --- | --- | --- |
| Single package | Root manifest is the published package (`name`, `version`, `exports`) | Full doc at root |
| Package monorepo | Private placeholder root; workspace globs `packages/*` | Thin root pointer; main package README has full usage |
| VSCode extension | `publisher` + `engines.vscode` | Full doc + marketplace badges |
| Project (app / site / service) | Nothing published; root builds and runs something | What it is + how to run it; no registry badges |
| Project monorepo | Private root; workspace globs `apps/*` (maybe plus `packages/*`) | Whole project, how to run, unit index; each app gets a README; published packages get the package treatment |

Decisive test: would anyone install it from a registry? No → project.
`private: true` alone proves nothing, and **a workspace file doesn't mean
monorepo** — decide by where the published manifest sits (a root package can
ship `pnpm-workspace.yaml` listing only `playground`).

Non-npm repos classify by their manifest (`go.mod`, `pyproject.toml`,
`Cargo.toml`, …), use that registry's badges
([readme.md § Header block](references/readme.md#header-block)) and that
ecosystem's task runner. CONTRIBUTING and AGENTS rules apply unchanged.

## Create

1. Classify.
2. Assets: keep existing banner/logo. Only if missing or a replacement is
   asked for, confirm style, content and colors, then generate at the root
   ([readme.md § Assets](references/readme.md#assets)).
3. Gather facts once: manifest (`name`, `version`, `description`, `license`,
   `repository`, `funding`, `publisher`, `scripts`, `author`,
   `maintainers`, `packageManager`, `devEngines`), pin files, LICENSE, src
   entry (exports, options), `.github/workflows`, docs-site URL, sibling
   repos, org CODE_OF_CONDUCT, existing docs.
4. Write each file from its reference.
5. Run each file's check list before handing off.

## Check

Read-only: report findings, fix only when asked. A missing file is a one-line
note, not a failure. Run each file's `§ Check` list. Across all files:
commands must exist in the manifest (drift is the top failure), versions must
match pin files, language must match the repo's docs, and each bilingual pair
must match section for section with working switch links.

## Handoff

- Files written, or findings per file by severity.
- Omitted sections and why — the user may know a source you couldn't see.
- Deferred items: jsDelivr URLs awaiting the first push (relative paths
  meanwhile), assets to generate, a drifted CLAUDE.md.
- Anything needing the user: funding URL, docs-site URL, asset style.
