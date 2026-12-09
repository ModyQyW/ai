# CONTRIBUTING.md — for human contributors

Audience: a person about to submit their first PR. It answers three
questions — can I run this locally, where does what live, what must I do
before opening the PR. Keep it concise and welcoming (nayafia's rule: too
much detail deters reading); state maintainer expectations honestly. GitHub
surfaces the file on the Contribute tab and when opening issues/PRs, so it
must not contradict the repo's issue/PR templates.

Location: repo root. GitHub also reads `.github/` and `docs/` (priority
`.github` > root > `docs`); this skill writes the root.

Every command comes from the scripts manifest (`package.json` `scripts` or
equivalent); every version from its pin file. If a section has no source,
leave it out and say so in the handoff.

## Create

Section order — headings follow the repo's language; the Chinese forms are
the common case, not a mandate:

1. `# 参与贡献` + a thanks line + one sentence naming what the doc covers
   (项目结构、本地开发流程、测试方式和提交规范).
2. `## 前置条件` — toolchain with exact pinned versions and where each pin
   lives: Node from `.node-version` / `devEngines.runtime`, pnpm from
   `packageManager` / `devEngines.packageManager`, Go from `go.mod`, …
   Never quote a version that isn't pinned somewhere in the repo. Projects
   add runtime services (DB, cache) when dev really needs them and `.env`
   setup — file names only, never values.
3. `## 仓库结构` — annotated tree of the real layout, each dir annotated
   with its actual role read from the code. Skip build-output noise
   (`dist`, `node_modules`).
4. `## 本地开发` — real script commands, each with a comment for what it
   does and in what order (e.g. build before playground, build before
   tests-against-dist). In a monorepo, give both the workspace-wide command
   and the per-package variant (`pnpm -C packages/<pkg> …` or
   `pnpm --filter <pkg> …`), and note the cross-package build order if one
   package must build before another.
5. `## 测试与检查` — run-all, single-file, typecheck, lint, lint:fix. Add a
   `### 测试说明` subsection when the test setup is non-obvious:
   fixture-driven flows, HTTP/env stubs, "tests run against `dist/`, build
   first".
6. `## 代码架构` (optional) — only when the layout isn't self-explanatory;
   a numbered walk of the main flow, one bullet per module.
7. `## 提交规范` — fork → branch naming (`feat/xxx`, `fix/xxx`, `docs/xxx`)
   → Conventional Commits → the exact pre-submit commands → push and open
   the PR.
8. `## Pull Request 指南` — focused scope (one problem per PR), which docs
   must be updated in sync (README compat table, types), CI must pass (name
   the real matrix), discuss-the-scheme-first note.
9. `## 发布` (optional) — maintainer-only release flow, only when
   verifiable from scripts/workflows (e.g. bumpp → tag → Release workflow →
   npm publish).
10. `## 行为准则` — link the org-level `CODE_OF_CONDUCT.md` only when it
    exists; never invent one.
11. Closing line pointing to GitHub Issues for questions.

## Check

1. Every command exists in the scripts manifest — drifted script names are
   the #1 failure.
2. Quoted versions match the pin files (`.node-version`, `packageManager`,
   `devEngines`, `go.mod`, …).
3. The tree matches the actual repo — dirs added, removed, or renamed since
   it was written are findings.
4. CI claims match `.github/workflows` — real matrix, real checks.
5. Branch/commit conventions match the repo's actual `git log` history.
6. Links resolve: Conventional Commits, the CODE_OF_CONDUCT path, the Issues
   URL (correct repo slug).
7. README and this file agree: the `参与贡献` section exists ↔ the file
   exists; the link path is correct.
8. Language matches the repo's existing docs.
