# README — published package

npm registry badges for row 1 (other registries:
[readme-registries.md](readme-registries.md)):

```html
<a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/v/<pkg>?style=for-the-badge" alt="NPM Version"></a>
<a href="https://npmx.dev/package/<pkg>"><img src="https://img.shields.io/npm/dm/<pkg>?style=for-the-badge" alt="NPM Downloads"></a>
```

## Single-package body

In order; drop sections that don't apply, never invent content:

- `## 目录` — only for long docs; every anchor must resolve (lowercase,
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

## Monorepo body

For all-package monorepos and the published packages of a mixed one. The
root README stays thin:

- `## 安装` — one command for the main package.
- `## 使用` — one minimal snippet, then 请阅读[在线文档](…)或各包 README
  文档了解使用方法.
- `## 感谢` — real upstream credits only.
- `## 关联项目` — sibling repos, one line each.
- `## 包` (optional) — 包名 + 一句话说明; no version column (it goes stale).

`packages/<pkg>/README.md`: `# <pkg>`, logo, badge rows (no banner), then the
full doc — `## 安装`, complete `## 使用` with config examples, API. Repeating
badges and install from the root is intended.
