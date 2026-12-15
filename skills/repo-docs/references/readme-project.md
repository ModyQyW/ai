# README — project (app / site / service)

Nothing published; the reader runs it. No registry badges. Drop what doesn't
apply:

- `## 简介` — what it is and who it serves; internal projects name the domain.
- `## 功能特性` — only if real and stable, else fold into 简介.
- `## 快速开始` — check runtimes (`node -v`, `pnpm -v` vs pin files), install,
  copy `.env.example` (never values), run the dev server. Real scripts only.
- `## 部署` — only if sourced from scripts, a Dockerfile or workflows.
- `## 目录结构` (optional) — annotated tree when the layout isn't obvious.
- `## 参与贡献` — link `CONTRIBUTING.md`; omit when the file won't exist.
- `## 许可证` — only with a LICENSE file; otherwise no section and no badge.

Project-monorepo root adds a unit index (apps and published packages, 一句话说明
each). Each app gets its own README for run/deploy detail; published packages
get a package README from [readme-package.md](readme-package.md#monorepo-body).
