# CONTRIBUTING.md

For someone about to open their first PR: how to run the repo, where things live, and what to do before the PR. Keep it short and welcoming, at the repo root, and consistent with the issue and PR templates.

Sections in order; drop any without a source:

- `# 参与贡献` — thanks, and one sentence on what the doc covers.
- `## 前置条件` — toolchain versions and where each is pinned; never quote an unpinned version. Projects add the services dev needs and `.env` file names, never values.
- `## 仓库结构` — annotated tree of the real layout, without generated directories.
- `## 本地开发` — commands in their required order. Monorepos cover workspace-wide and per-package commands and the build order.
- `## 测试与检查` — all tests, a single file, typecheck, lint. Add `### 测试说明` for non-obvious setups, such as tests that run against `dist/`.
- `## 代码架构` (optional) — the main flow, when the layout doesn't explain it.
- `## 提交规范` — branch and commit conventions that match `git log`, and the exact commands to run before submitting.
- `## Pull Request 指南` — one problem per PR, docs to update with it, the real CI checks, and discussing large changes first.
- `## 发布` (optional) — only when scripts or workflows show the release flow.
- `## 行为准则` — only when the org has a `CODE_OF_CONDUCT.md` to link.
- A closing line pointing to GitHub Issues.
