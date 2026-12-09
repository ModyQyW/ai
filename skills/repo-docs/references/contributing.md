# CONTRIBUTING.md — for human contributors

For someone about to open their first PR: can I run this, where does what
live, what must I do before the PR. Keep it short and welcoming, state
maintainer expectations honestly, and never contradict the issue/PR
templates. Written at the repo root. Commands come from the scripts manifest,
versions from pin files; unsourced sections are left out.

## Create

Headings follow the repo's language (Chinese shown):

1. `# 参与贡献`, a thanks line, one sentence on what the doc covers.
2. `## 前置条件` — toolchain with pinned versions and where each is pinned
   (`.node-version` / `devEngines.runtime`, `packageManager`, `go.mod`, …).
   Never quote an unpinned version. Projects add the runtime services dev
   needs and `.env` file names (never values).
3. `## 仓库结构` — annotated tree of the real layout, roles read from code;
   skip `dist`, `node_modules`.
4. `## 本地开发` — real commands with what each does and their order (e.g.
   build before playground). Monorepos: workspace-wide and per-package
   (`pnpm -C packages/<pkg> …` / `--filter`), plus cross-package build order.
5. `## 测试与检查` — all, single file, typecheck, lint, lint:fix. Add
   `### 测试说明` for non-obvious setups (fixtures, stubs, tests run against
   `dist/`).
6. `## 代码架构` (optional) — numbered walk of the main flow, only when the
   layout isn't self-explanatory.
7. `## 提交规范` — fork → branch (`feat/xxx`, `fix/xxx`, `docs/xxx`) →
   Conventional Commits → exact pre-submit commands → push and open the PR.
8. `## Pull Request 指南` — one problem per PR, docs to update with it, the
   real CI matrix, discuss larger schemes first.
9. `## 发布` (optional) — maintainer release flow, only if verifiable from
   scripts or workflows.
10. `## 行为准则` — link the org `CODE_OF_CONDUCT.md` only if it exists.
11. Closing line pointing to GitHub Issues.

## Check

1. Every command exists in the manifest.
2. Versions match the pin files.
3. The tree matches the repo.
4. CI claims match `.github/workflows`.
5. Branch and commit conventions match `git log`.
6. Links resolve (Conventional Commits, CODE_OF_CONDUCT, Issues slug).
7. README's `参与贡献` section exists exactly when this file does, with a
   correct link.
8. Language matches the repo's docs.
