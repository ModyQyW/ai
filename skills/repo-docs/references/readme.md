# README.md

Read this after Step 0 in SKILL.md has classified the repo. The repo shape
picked there decides which body section applies:

- **Single npm package** → [Header](#header-block) + [Single-package body](#single-package-body)
- **VSCode extension** → [Header](#header-block) + [VSCode extension body](#vscode-extension-body)
- **Monorepo of published packages** → [Header](#header-block) + [Monorepo body](#monorepo-body)
- **Project (app / site / service)** → [Header](#header-block) + [Project body](#project-body)
- **Project monorepo** → [Header](#header-block) + [Project body](#project-body) at the root + per-unit READMEs

Sections here: [Assets](#assets) · [Header block](#header-block) ·
[Monorepo body](#monorepo-body) · [Single-package body](#single-package-body) ·
[VSCode extension body](#vscode-extension-body) · [Project body](#project-body) ·
[Check](#check).

## Assets

Banner and logo — generate these first in create mode. The repo root carries
`banner.svg` (1280×320) and `logo.svg` (256×256) unless the user says
otherwise.

1. **Existing assets stay untouched.** If the repo already has `logo.svg` and
   `banner.svg`, keep them — no regeneration, no re-asking — unless the user
   explicitly asks to replace them.
2. **Missing assets, or an explicit replacement request, require confirmation
   first.** Ask (AskUserQuestion or equivalent) with concrete proposals:
   style direction, subject/content, colors, and any text — a banner usually
   carries the project name, the logo is the square mark. Never generate
   without this confirmation.
3. **Deliver true vector SVG — write the SVG code, not a wrapped bitmap.**
   Hand-write the file at the repo root with real vector elements (`<rect>`,
   `<circle>`, `<path>`, gradients, strokes, `<text>` for the project name)
   on the exact canvas (`viewBox="0 0 1280 320"` / `"0 0 256 256"`). Banners
   and logos are flat geometric designs, so hand-written SVG stays crisp at
   any scale and weighs a few KB. Keep text on generic font families
   (`sans-serif`) so it renders on any machine.
4. The **baoyu-image-gen** skill is for drafting a look, not the deliverable:
   if the confirmed style needs an AI-generated visual, generate a raster
   draft there (`--size 1280x320` / `--size 256x256`; some providers cap
   custom ratios at 3:1, so resize/pad a 4:1 banner afterwards), then
   recreate that design as true vector. Never deliver a raster wrapped in an
   SVG container (base64 `<image>`) unless the user explicitly accepts that
   format.
5. Reference the assets from the README through the jsDelivr CDN, not
   relative paths:

   ```
   https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg
   ```

   `@main` is a branch, `@v1.2.3` a tag. The CDN serves a file only after it
   exists on that branch/tag — if the README is written before the first
   push, use the relative path for now and switch to the CDN URL after push;
   say so in the handoff.

## Header block

Order: banner → `# <pkg>` H1 (the package name; an extension's display
name; a project's `package.json` `name` or repo name) → logo → badge row 1
(by package type) → badge row 2 → one-sentence description → DeepWiki line →
sponsor (only when funding exists). The body sections below start after this
block, so they add no second H1. Badges use `style=for-the-badge`; keep any repo-specific colors
already in use. The banner goes ABOVE the H1 at `width="100%"` — never wrap it
in a centering container; `logo.svg` goes BELOW the H1, centered with
`align="center"` — GitHub strips `style` attributes when rendering READMEs, so
`style="text-align: center"` will NOT center it; only the `align` attribute
survives.

Badge links to repo files (LICENSE, go.mod) are absolute GitHub `blob` URLs.
Fill `<default-branch>` from git — `git symbolic-ref --short
refs/remotes/origin/HEAD` (strip `origin/`) or `gh repo view --json
defaultBranchRef` — never assume `main`.

```html
<!-- banner, above the H1 — width 100%, no centering wrapper -->
<a href="<docs-site-or-repo>"><img src="https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg" alt="banner" width="100%"/></a>

# <pkg>

<!-- logo, below the H1 — align attribute, not style: GitHub strips style -->
<p align="center">
  <img src="https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/logo.svg" alt="logo" width="256" height="256"/>
</p>
```

**NPM package — badge row 1** (License, Stars, npm version, npm downloads):

```html
<p align="center">
  <a href="https://github.com/<org>/<repo>/blob/<default-branch>/LICENSE"><img src="https://img.shields.io/github/license/<org>/<repo>?style=for-the-badge" alt="License"></a>
  <a href="https://github.com/<org>/<repo>/stargazers"><img src="https://img.shields.io/github/stars/<org>/<repo>?style=for-the-badge" alt="Stars"></a>
  <a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/v/<pkg>?style=for-the-badge" alt="NPM Version"></a>
  <a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/dm/<pkg>?style=for-the-badge" alt="NPM Downloads"></a>
</p>
```

**VSCode extension — badge row 1** (License, Stars, VSCode version, VSCode
downloads):

```html
<p align="center">
  <a href="https://github.com/<org>/<repo>/blob/<default-branch>/LICENSE"><img src="https://img.shields.io/github/license/<org>/<repo>?style=for-the-badge" alt="License"></a>
  <a href="https://github.com/<org>/<repo>/stargazers"><img src="https://img.shields.io/github/stars/<org>/<repo>?style=for-the-badge" alt="Stars"></a>
  <a href="https://marketplace.visualstudio.com/items?itemName=<publisher>.<ext>"><img src="https://vsmarketplacebadges.dev/version-short/<publisher>.<ext>.svg?style=for-the-badge" alt="VSCode Version"></a>
  <a href="https://marketplace.visualstudio.com/items?itemName=<publisher>.<ext>"><img src="https://vsmarketplacebadges.dev/downloads-short/<publisher>.<ext>.svg?style=for-the-badge" alt="VSCode Downloads"></a>
</p>
```

**Project — badge row 1** (no npm/marketplace badges — nothing is published;
drop Stars when the repo isn't public on GitHub, drop License when there's no
LICENSE file):

```html
<p align="center">
  <a href="https://github.com/<org>/<repo>/blob/<default-branch>/LICENSE"><img src="https://img.shields.io/github/license/<org>/<repo>?style=for-the-badge" alt="License"></a>
  <a href="https://github.com/<org>/<repo>/stargazers"><img src="https://img.shields.io/github/stars/<org>/<repo>?style=for-the-badge" alt="Stars"></a>
</p>
```

**Non-npm registries.** Reuse the `<p align="center">` wrapper and the
License and Stars lines (first, in that order) from the rows above; the
fragments below are just the registry badges that replace the npm ones after
them. Stars and
License stay on the ecosystem-agnostic `github/*` endpoints. All paths below
are verified against live packages.

Rust — crates.io (License, Stars, version, downloads):

```html
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/v/<crate>?style=for-the-badge" alt="Version"></a>
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/d/<crate>?style=for-the-badge" alt="Downloads"></a>
```

Python — PyPI (License, Stars, version, Python versions, downloads):

```html
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/v/<package>?style=for-the-badge" alt="Version"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/pyversions/<package>?style=for-the-badge" alt="Python Versions"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/dm/<package>?style=for-the-badge" alt="Downloads"></a>
```

Go — pkg.go.dev (License, Stars, Go Reference, version, go.mod version). Go
has no download count. The pkg.go.dev badge is a fixed image and ignores
`style=for-the-badge`, so it won't match the others — accept the mismatch or
drop it. `<module>` is the full import path (`github.com/<org>/<repo>`). Do
NOT add a goreportcard badge — that service is retired.

```html
<a href="https://pkg.go.dev/<module>"><img src="https://pkg.go.dev/badge/<module>.svg" alt="Go Reference"></a>
<a href="https://github.com/<org>/<repo>/tags"><img src="https://img.shields.io/github/v/tag/<org>/<repo>?sort=semver&style=for-the-badge" alt="Version"></a>
<a href="https://github.com/<org>/<repo>/blob/<default-branch>/go.mod"><img src="https://img.shields.io/github/go-mod/go-version/<org>/<repo>?style=for-the-badge" alt="Go Version"></a>
```

**Badge row 2 — people.** Author comes from `package.json` `author`;
Maintainer from `maintainers` or the repo owner. When both are the same
person, use ONE merged badge — `&` must be URL-encoded as `%26`:

```html
<p align="center">
  <a href="https://github.com/<author>"><img src="https://img.shields.io/badge/Author-<name>-blue?style=for-the-badge" alt="Author"></a>
  <a href="https://github.com/<maintainer>"><img src="https://img.shields.io/badge/Maintainer-<name>-blue?style=for-the-badge" alt="Maintainer"></a>
</p>
<!-- merged when author == maintainer: -->
<p align="center">
  <a href="https://github.com/<name>"><img src="https://img.shields.io/badge/Author%20%26%20Maintainer-<name>-blue?style=for-the-badge" alt="Author & Maintainer"></a>
</p>
```

**Closing lines of the header:**

```markdown
<一句话描述，语言跟随仓库>

不想看文档？直接问 AI 🤖 <a href="https://deepwiki.com/<org>/<repo>"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>

> **请考虑持续[赞助](<sponsor-url>)以维持该项目的持续健康发展，非常感谢！🙏**
```

Description, DeepWiki line and sponsor text follow the repo's language — the
Chinese forms above are the common case. When the repo has no existing README
to match, use the language of the user's request. The sponsor line exists only
when the project actually has funding (`package.json` `funding`,
`.github/FUNDING.yml`). DeepWiki indexes public GitHub repos — omit the whole
line for private projects.

## Monorepo body

For the package side of a monorepo — use it as-is for an all-packages
monorepo, and for the published packages of a mixed project monorepo. Root
README — thin; it defers to the docs site and package READMEs:

- `## 安装` — one command for the main package
- `## 使用` — one minimal snippet (e.g. registering the plugin), then a
  pointer: 请阅读[在线文档](…)或各包 README 文档了解使用方法
- `## 感谢` — upstream / inspiration credits (only if real)
- `## 关联项目` — sibling repos, one line each with a short description
- `## 包` (optional package index) — table of 包名 + 一句话说明 only, no
  version column: npm badges already carry versions and a table column goes
  stale

Main package `packages/<pkg>/README.md` — `# <pkg>` H1, `logo.svg` below it,
then the badge rows (no banner — the root README carries it), then the FULL
user doc: `## 安装`, `## 使用` (complete, with config-file examples), API
details. Duplicating badges/install/snippet between root and package is
intentional; the root stays thin.

## Single-package body

After the header block, in order — trim sections that don't apply, never
invent content for them. The headings below are the Simplified-Chinese
defaults; follow the repo's language:

- `## 目录` — TOC, only when the doc is long. Anchors follow GitHub's rules
  (lowercase, spaces → `-`, punctuation dropped); verify Chinese headings
  actually resolve.
- `## 简介` — 2–3 sentences on what it does and for whom.
- `## 平台兼容性` — only for multi-platform libraries; fill a √ only from
  evidence (docs, CI), not optimism. A dev tool instead gets a `## 兼容性`
  version matrix pairing its own released versions with its dependency's
  ranges.
- `## 安装` — real command, real package name. Note peer coupling if it
  exists (e.g. a plugin's minor version tracks its host library).
- `## 快速开始` — the shortest working snippet.
- `## 使用` — one subsection per feature, each with a runnable snippet.
- `## API 参考` — one subsection per export; signatures copied from src,
  never guessed.
- `## 版本策略` — only if versioning is coupled to a dependency.
- `## 参与贡献` — link `CONTRIBUTING.md`. In the default three-file mode the
  file is generated in the same run, so the section has a target; in a
  README-only run with no file in the repo, omit the section — that's
  correct too.
- `## 许可证` — the license name from `package.json` `license`, linked to
  the LICENSE file (same absolute URL as the badge). Heading follows the repo's language (许可证 / License).

## VSCode extension body

An extension isn't installed from npm and has no public API — users install it
from the marketplace (the badge row already links there) and drive it through
commands and settings. So the body documents behavior, not an API. After the
header block, in order, trimming what doesn't apply:

- `## 简介` — what it does. A screenshot or GIF of it working earns its place
  here more than a paragraph does.
- `## 功能` — the features, one bullet or subsection each.
- `## 要求` (optional) — other extensions, runtimes, or tools it needs; omit
  when there are none, never invent a requirement.
- `## 扩展设置` — every `contributes.configuration` key with its default and
  what it changes, read from `package.json` — this is the extension's real
  contract with the user.
- `## 命令` — every user-facing `contributes.commands` entry (what shows in
  the command palette), from `package.json`.
- `## 已知问题` (optional) — real, current limitations only.
- `## 参与贡献` / `## 许可证` — same rules as the single-package body.

## Project body

App, site, or service — nothing published, so the reader runs the code
instead of installing it. After the header block, in order — trim sections
that don't apply, never invent content for them; headings follow the repo's
language:

- `## 简介` — what it is and who it serves; an internal/business project
  states its domain plainly.
- `## 功能特性` — only when the feature list is real and stable; otherwise
  fold it into 简介.
- `## 快速开始` — replaces the lib's `安装`: check runtime versions (`node -v` /
  `pnpm -v` with the expected values from the pin files), install deps, set up env (copy `.env.example`; never real values),
  run the dev server. Real script names only.
- `## 部署` — only when verifiable from scripts, a Dockerfile, or workflows.
  No sourced deploy path → leave it out and say so.
- `## 目录结构` (optional) — annotated tree when the layout isn't obvious.
- `## 参与贡献` — link `CONTRIBUTING.md`; same rule as the package body.
- `## 许可证` — only when a LICENSE file exists. Private/internal projects
  often ship none — omit both the section and the License badge, never guess.

Project-monorepo root: the body above describes the whole project, plus a
unit index — table of apps (and published packages) with 一句话说明 each. Each
app dir carries its own README for app-specific run/deploy detail; published
packages additionally get the full package README (see Monorepo body).

## Check

Report findings first; apply fixes only when asked (reviews are read-only by
default). Ordered by how often each fails:

1. **Badge URLs** name this repo and this package — slug in the stars URL,
   package/publisher in the registry URLs. Copy-paste from a sibling project
   is the #1 failure. **Row-1 order** follows the type's header template —
   License → Stars → registry badges, version before downloads (Project rows
   end at Stars).
2. **License and go.mod links** are absolute GitHub `blob/<default-branch>`
   URLs naming the repo's real default branch — a hard-coded `main` 404s on
   a `master` repo.
3. **Install command** matches `package.json` `name` exactly.
4. **Versions quoted in prose** match `package.json` `version` — they drift.
5. **License section** matches `package.json` `license` and the LICENSE file;
   a repo with no LICENSE file must have neither the section nor the badge.
6. **TOC anchors** resolve for every heading (Chinese headings: spaces → `-`,
   punctuation stripped, case lowered).
7. **Links** resolve: docs site, DeepWiki (`deepwiki.com/<org>/<repo>`),
   Marketplace pages, CONTRIBUTING (the section must not exist if
   the file doesn't), 关联项目 repos, and the jsDelivr asset URLs — a 404
   there means the asset isn't on that branch/tag yet.
8. **Assets** exist at the repo root at the right dimensions (1280×320 /
   256×256).
9. **Code snippets** — import specifiers exist in `package.json`
   `exports`/`main`; option names exist in the source types.
10. **Monorepo root stays thin** — full usage belongs in
    `packages/<pkg>/README.md`, which must exist for every published package.
11. **Language** matches the repo's existing README.
12. **Description** doesn't contradict `package.json` `description`.
13. **People badges** match `package.json` `author`/`maintainers`; merged
    into one badge when they're the same person.
14. **Project READMEs** — no registry badges (npm / marketplace) on a repo
    that publishes nothing; Stars/License badges drop out when the repo
    isn't public / LICENSE is missing; 快速开始 and 部署 commands match real
    scripts and files (`.env.example`), never values.
15. **VSCode extension READMEs** — 扩展设置 and 命令 match `package.json`
    `contributes.configuration` / `contributes.commands` exactly: nothing
    invented, nothing silently dropped, defaults quoted correctly.
