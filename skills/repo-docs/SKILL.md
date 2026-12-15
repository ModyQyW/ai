---
name: repo-docs
description: Create or audit a repo's README.md, CONTRIBUTING.md and AGENTS.md, plus banner and logo SVGs, with every fact traced to a file and bilingual pairs kept in sync. Use to write, check or improve these docs, 写 README, 写 AGENTS.md, or /repo-docs. Not for API references, changelogs or design docs; to slim agent instructions, use agent-docs-prune.
compatibility: The check script needs git and Node.js or Bun.
---

# repo-docs

Create or check README.md, CONTRIBUTING.md and AGENTS.md (all three unless the
user names one; then read only its references), plus `banner.svg` /
`logo.svg`. Per-file detail and check lists:

- README header block — [references/readme.md](references/readme.md), plus
  the body reference Step 0 picks
- CONTRIBUTING — [references/contributing.md](references/contributing.md)
- AGENTS — [references/agents-md.md](references/agents-md.md)
- Banner and logo, only when creating them — [references/assets.md](references/assets.md)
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
- **Locations:** CONTRIBUTING.md and AGENTS.md at the root; AGENTS.md also in
  a workspace member or module whose rules differ enough from root. The
  nearest AGENTS.md wins; chat instructions override all.
- **CLAUDE.md:** never generate, sync or edit it. A real file that drifted
  from AGENTS.md is a handoff note.

## Step 0 — Classify

Read the root manifest and any workspace file. Published package vs project
sets the README style; single vs monorepo sets where content lives.

| Shape | Signature | README | Body reference |
| --- | --- | --- | --- |
| Single package | Root manifest is the published package (`name`, `version`, `exports`) | Full doc at root | [readme-package.md](references/readme-package.md) |
| Package monorepo | Private placeholder root; workspace globs `packages/*` | Thin root pointer; main package README has full usage | [readme-package.md](references/readme-package.md) |
| VSCode extension | `publisher` + `engines.vscode` | Full doc + marketplace badges | [readme-vscode.md](references/readme-vscode.md) |
| Project (app / site / service) | Nothing published; root builds and runs something | What it is + how to run it; no registry badges | [readme-project.md](references/readme-project.md) |
| Project monorepo | Private root; workspace globs `apps/*` (maybe plus `packages/*`) | Whole project, how to run, unit index; each app gets a README; published packages get the package treatment | [readme-project.md](references/readme-project.md) |

Decisive test: would anyone install it from a registry? No → project.
`private: true` alone proves nothing, and **a workspace file doesn't mean
monorepo** — decide by where the published manifest sits (a root package can
ship `pnpm-workspace.yaml` listing only `playground`).

Non-npm repos classify by their manifest (`go.mod`, `pyproject.toml`,
`Cargo.toml`, …), take their badges from
[readme-registries.md](references/readme-registries.md) and use that
ecosystem's task runner. CONTRIBUTING and AGENTS rules apply unchanged.

## Create

1. Classify.
2. Assets: keep existing banner/logo. Only if missing or a replacement is
   asked for, confirm style, content and colors, then generate at the root
   ([assets.md](references/assets.md)).
3. Gather facts once: manifest (`name`, `version`, `description`, `license`,
   `repository`, `funding`, `publisher`, `scripts`, `author`,
   `maintainers`, `packageManager`, `devEngines`), pin files, LICENSE, src
   entry (exports, options), `.github/workflows`, docs-site URL, sibling
   repos, org CODE_OF_CONDUCT, existing docs.
4. Write each file from its reference.
5. Run the check script and each file's check list before handing off.

## Check

Read-only: report findings, fix only when asked. A missing file is a one-line
note, not a failure.

1. Run `scripts/check.mjs`, which sits next to this file, with `node` or
   `bun` and the repo root as its argument (a global install usually puts it
   at `~/.agents/skills/repo-docs/scripts/check.mjs`). It prints
   `file:line: message` for what a machine can decide: local links and
   anchors, `<pm> run` commands against `scripts`, badge and asset URLs
   against this repo and package, bilingual pairs, asset sizes. Its output is
   claims — confirm each before reporting it. It reads npm manifests only;
   elsewhere check commands against the task runner by hand.
2. Run each file's `§ Check` list for what needs reading: versions against
   pin files, behavior against src, language against the repo's docs.

## Handoff

- Files written, or findings per file by severity.
- Omitted sections and why — the user may know a source you couldn't see.
- Deferred items: jsDelivr URLs awaiting the first push (relative paths
  meanwhile), assets to generate, a drifted CLAUDE.md.
- Anything needing the user: funding URL, docs-site URL, asset style.
