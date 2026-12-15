# README.md

Every README is the header block below plus the body from the reference
Step 0 picked. Bodies add no second H1, and their headings follow the repo's
language (Chinese shown).

## Header block

Order: banner → `# <name>` (package name, extension display name, or project
name) → logo → badge row 1 → badge row 2 → one-sentence description →
DeepWiki line → sponsor line. Badges use `style=for-the-badge`; keep
repo-specific colors already in use. The banner sits above the H1 at
`width="100%"` with no wrapper; the logo sits below, centered with
`align="center"` — GitHub strips `style`.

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

**Badge row 1** — License, Stars, then the registry badges from the shape's
reference, version before downloads. Projects stop at Stars; drop Stars for a
non-public repo and License without a LICENSE file.

```html
<p align="center">
  <a href="https://github.com/<org>/<repo>/blob/<default-branch>/LICENSE"><img src="https://img.shields.io/github/license/<org>/<repo>?style=for-the-badge" alt="License"></a>
  <a href="https://github.com/<org>/<repo>/stargazers"><img src="https://img.shields.io/github/stars/<org>/<repo>?style=for-the-badge" alt="Stars"></a>
  <!-- registry badges -->
</p>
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

**Closing lines** (in the repo's language):

```markdown
<一句话描述>

不想看文档？直接问 AI 🤖 <a href="https://deepwiki.com/<org>/<repo>"><img src="https://deepwiki.com/badge.svg" alt="Ask DeepWiki"></a>

> **请考虑持续[赞助](<sponsor-url>)以维持该项目的持续健康发展，非常感谢！🙏**
```

DeepWiki only for public repos. Sponsor line only with real funding
(`funding`, `.github/FUNDING.yml`).

## Check

The check script covers badge and asset URLs naming this repo and package,
`blob/` links on the default branch, the install command, local links and TOC
anchors, asset sizes, the License and 参与贡献 couplings, and extension
settings and commands being listed. By hand, most frequent failures first:

1. Row-1 order is License → Stars → version → downloads.
2. Versions in prose match the manifest `version`.
3. The license section names the manifest `license`.
4. External links resolve: docs site, DeepWiki, Marketplace, 关联项目,
   jsDelivr assets (404 = not on that ref yet).
5. Snippet imports exist in `exports`/`main`; option names exist in source
   types.
6. Monorepo root is thin; every published package has its full README.
7. Language matches the repo's existing README.
8. Description agrees with the manifest `description`.
9. People badges match `author`/`maintainers`, merged when the same person.
10. Projects: no registry badges; Stars/License dropped when not public / no
    LICENSE; 快速开始 and 部署 match real scripts and files.
11. Extensions: defaults in 扩展设置 match `contributes.configuration`.
