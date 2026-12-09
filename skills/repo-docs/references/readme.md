# README.md

Every README is the [Header block](#header-block) plus the body for the shape
Step 0 picked: [Single-package](#single-package-body),
[VSCode extension](#vscode-extension-body), [Monorepo](#monorepo-body),
[Project](#project-body) (project monorepos: Project body at the root plus
per-unit READMEs). Then run [Check](#check).

## Assets

Root `banner.svg` (1280×320) and `logo.svg` (256×256) unless the user says
otherwise.

1. Existing assets stay untouched unless the user asks to replace them.
2. Missing or replaced assets: first confirm style, subject, colors and any
   text with concrete proposals (AskUserQuestion). Never generate unconfirmed.
3. Hand-write true vector SVG (`<rect>`, `<path>`, gradients, `<text>` in
   `sans-serif`) on the exact `viewBox` (`0 0 1280 320` / `0 0 256 256`).
4. **baoyu-image-gen** only drafts a look (`--size 1280x320` /
   `--size 256x256`; pad a 4:1 banner if the provider caps at 3:1); then
   recreate it as vector. Never ship a raster inside an SVG (base64
   `<image>`) unless the user accepts it.
5. README references them via jsDelivr:
   `https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg`
   (`@main` branch, `@v1.2.3` tag). Before the first push the CDN 404s: use
   relative paths and say so in the handoff.

## Header block

Order: banner → `# <name>` (package name, extension display name, or project
name) → logo → badge row 1 → badge row 2 → one-sentence description →
DeepWiki line → sponsor line. Bodies add no second H1. Badges use
`style=for-the-badge`; keep repo-specific colors already in use. The banner
sits above the H1 at `width="100%"` with no wrapper; the logo sits below,
centered with `align="center"` — GitHub strips `style`.

Links to repo files are absolute `blob/<default-branch>` URLs. Read the
branch from `git symbolic-ref --short refs/remotes/origin/HEAD` or
`gh repo view --json defaultBranchRef`; never assume `main`.

```html
<a href="<docs-site-or-repo>"><img src="https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg" alt="banner" width="100%"/></a>

# <name>

<p align="center">
  <img src="https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/logo.svg" alt="logo" width="256" height="256"/>
</p>
```

**Badge row 1** — License, Stars, then the registry badges, version before
downloads. Projects stop at Stars; drop Stars for a non-public repo and
License without a LICENSE file.

```html
<p align="center">
  <a href="https://github.com/<org>/<repo>/blob/<default-branch>/LICENSE"><img src="https://img.shields.io/github/license/<org>/<repo>?style=for-the-badge" alt="License"></a>
  <a href="https://github.com/<org>/<repo>/stargazers"><img src="https://img.shields.io/github/stars/<org>/<repo>?style=for-the-badge" alt="Stars"></a>
  <!-- registry badges -->
</p>
```

npm:

```html
<a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/v/<pkg>?style=for-the-badge" alt="NPM Version"></a>
<a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/dm/<pkg>?style=for-the-badge" alt="NPM Downloads"></a>
```

VSCode Marketplace:

```html
<a href="https://marketplace.visualstudio.com/items?itemName=<publisher>.<ext>"><img src="https://vsmarketplacebadges.dev/version-short/<publisher>.<ext>.svg?style=for-the-badge" alt="VSCode Version"></a>
<a href="https://marketplace.visualstudio.com/items?itemName=<publisher>.<ext>"><img src="https://vsmarketplacebadges.dev/downloads-short/<publisher>.<ext>.svg?style=for-the-badge" alt="VSCode Downloads"></a>
```

crates.io:

```html
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/v/<crate>?style=for-the-badge" alt="Version"></a>
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/d/<crate>?style=for-the-badge" alt="Downloads"></a>
```

PyPI:

```html
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/v/<package>?style=for-the-badge" alt="Version"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/pyversions/<package>?style=for-the-badge" alt="Python Versions"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/dm/<package>?style=for-the-badge" alt="Downloads"></a>
```

Go (`<module>` is the full import path; no download count exists; the
pkg.go.dev badge ignores `style`, so accept the mismatch or drop it; never
add goreportcard — it's retired):

```html
<a href="https://pkg.go.dev/<module>"><img src="https://pkg.go.dev/badge/<module>.svg" alt="Go Reference"></a>
<a href="https://github.com/<org>/<repo>/tags"><img src="https://img.shields.io/github/v/tag/<org>/<repo>?sort=semver&style=for-the-badge" alt="Version"></a>
<a href="https://github.com/<org>/<repo>/blob/<default-branch>/go.mod"><img src="https://img.shields.io/github/go-mod/go-version/<org>/<repo>?style=for-the-badge" alt="Go Version"></a>
```

**Badge row 2** — Author from `author`, Maintainer from `maintainers` or the
repo owner. Same person → one merged badge (`&` as `%26`):

```html
<p align="center">
  <a href="https://github.com/<author>"><img src="https://img.shields.io/badge/Author-<name>-blue?style=for-the-badge" alt="Author"></a>
  <a href="https://github.com/<maintainer>"><img src="https://img.shields.io/badge/Maintainer-<name>-blue?style=for-the-badge" alt="Maintainer"></a>
</p>
<!-- or, merged: -->
<p align="center">
  <a href="https://github.com/<name>"><img src="https://img.shields.io/badge/Author%20%26%20Maintainer-<name>-blue?style=for-the-badge" alt="Author & Maintainer"></a>
</p>
```

**Closing lines** (in the repo's language; Chinese shown):

```markdown
<一句话描述>

不想看文档？直接问 AI 🤖 <a href="https://deepwiki.com/<org>/<repo>"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>

> **请考虑持续[赞助](<sponsor-url>)以维持该项目的持续健康发展，非常感谢！🙏**
```

DeepWiki only for public repos. Sponsor line only with real funding
(`funding`, `.github/FUNDING.yml`).

## Monorepo body

Used for all-package monorepos and the published packages of a mixed one.
The root README stays thin:

- `## 安装` — one command for the main package.
- `## 使用` — one minimal snippet, then 请阅读[在线文档](…)或各包 README
  文档了解使用方法.
- `## 感谢` — real upstream credits only.
- `## 关联项目` — sibling repos, one line each.
- `## 包` (optional) — 包名 + 一句话说明; no version column (it goes stale).

`packages/<pkg>/README.md`: `# <pkg>`, logo, badge rows (no banner), then the
full doc — `## 安装`, complete `## 使用` with config examples, API. Repeating
badges and install from the root is intended.

## Single-package body

In order; drop sections that don't apply, never invent content. Headings
follow the repo's language:

- `## 目录` — only for long docs; verify every anchor resolves (lowercase,
  spaces → `-`, punctuation dropped), Chinese headings included.
- `## 简介` — 2–3 sentences: what and for whom.
- `## 平台兼容性` — multi-platform libraries only; a √ needs evidence (docs,
  CI). Dev tools get `## 兼容性`: own versions vs the dependency's ranges.
- `## 安装` — real command and name; note peer coupling (e.g. minor tracks
  the host library).
- `## 快速开始` — shortest working snippet.
- `## 使用` — one subsection and runnable snippet per feature.
- `## API 参考` — one subsection per export, signatures copied from src.
- `## 版本策略` — only if versioning is coupled to a dependency.
- `## 参与贡献` — link `CONTRIBUTING.md`; omit when the file won't exist.
- `## 许可证` — `license` name linked to LICENSE (same URL as the badge).

## VSCode extension body

Installed from the marketplace, driven by commands and settings — document
behavior, not an API:

- `## 简介` — what it does; a screenshot or GIF beats a paragraph.
- `## 功能` — one bullet or subsection per feature.
- `## 要求` (optional) — real requirements only.
- `## 扩展设置` — every `contributes.configuration` key with default and
  effect.
- `## 命令` — every user-facing `contributes.commands` entry.
- `## 已知问题` (optional) — real, current limits only.
- `## 参与贡献` / `## 许可证` — as in the single-package body.

## Project body

Nothing published; the reader runs it. Drop what doesn't apply:

- `## 简介` — what it is and who it serves; internal projects name the domain.
- `## 功能特性` — only if real and stable, else fold into 简介.
- `## 快速开始` — check runtimes (`node -v`, `pnpm -v` vs pin files), install,
  copy `.env.example` (never values), run the dev server. Real scripts only.
- `## 部署` — only if sourced from scripts, a Dockerfile or workflows.
- `## 目录结构` (optional) — annotated tree when the layout isn't obvious.
- `## 参与贡献` — as in the single-package body.
- `## 许可证` — only with a LICENSE file; otherwise no section and no badge.

Project-monorepo root adds a unit index (apps and published packages, 一句话说明
each). Each app gets its own README for run/deploy detail; published packages
also get the Monorepo body's package README.

## Check

Read-only; fix only when asked. Most frequent failures first:

1. Badge URLs name this repo and package (sibling copy-paste is the top
   failure); row-1 order is License → Stars → version → downloads.
2. LICENSE and go.mod links use the real default branch.
3. Install command matches the manifest `name`.
4. Versions in prose match the manifest `version`.
5. License section and badge match `license` and LICENSE; neither without the
   file.
6. TOC anchors resolve.
7. Links resolve: docs site, DeepWiki, Marketplace, CONTRIBUTING (no section
   without the file), 关联项目, jsDelivr assets (404 = not on that ref yet).
8. Assets exist at the root at 1280×320 / 256×256.
9. Snippet imports exist in `exports`/`main`; option names exist in source
   types.
10. Monorepo root is thin; every published package has its full README.
11. Language matches the repo's existing README.
12. Description agrees with the manifest `description`.
13. People badges match `author`/`maintainers`, merged when the same person.
14. Projects: no registry badges; Stars/License dropped when not public / no
    LICENSE; 快速开始 and 部署 match real scripts and files.
15. Extensions: 扩展设置 and 命令 match `contributes.configuration` /
    `contributes.commands` exactly, defaults included.
