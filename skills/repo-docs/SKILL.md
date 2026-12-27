---
name: repo-docs
description: Use when the user seeks to create, check or improve a repo's README, CONTRIBUTING or AGENTS.md, or its banner and logo, including getting a repo ready to publish or easier for newcomers to use and contribute to. For slimming down agent instructions, use agent-docs-prune.
compatibility: The check script needs git and Node.js or Bun.
---

Give the repo a README.md, CONTRIBUTING.md and AGENTS.md that its readers can trust: users, contributors and coding agents respectively. Cover all three unless the user names one.

A request to check or audit is read-only: report findings and fix them only when asked. A missing file is a one-line note, not a failure.

## Constraints

- Every fact traces to a file: names, versions and commands to the manifest or pin files, API and option names to source, CI claims to workflows, license to LICENSE. Leave out what has no source and say so.
- Follow the language of the existing docs, else the user's request. Section headings in the references are shown in Chinese; translate them to match.
- A bilingual pair (`README.md` + `README.zh-CN.md`, also for CONTRIBUTING and in packages) is one document: same sections, order, commands and badges, each with a switch line near the top (`English | [简体中文](./README.zh-CN.md)`). Start a pair only when asked. AGENTS.md is never paired.
- Never create, sync or edit CLAUDE.md; report one that has drifted from AGENTS.md.
- Keep an existing banner and logo unless the user asks to replace them.

## Repo shape

The shape decides the README. Ask whether anyone would install it from a registry. `private: true` or a workspace file alone settles nothing; look at where the published manifest sits.

- **Published package**, single or monorepo: [readme-package.md](references/readme-package.md), plus [readme-registries.md](references/readme-registries.md) for crates.io, PyPI or Go badges.
- **VSCode extension** (`publisher` and `engines.vscode`): [readme-vscode.md](references/readme-vscode.md).
- **Anything else**, such as an app, site or service, single or monorepo: [readme-project.md](references/readme-project.md). Packages it publishes follow the package reference.

## References

Read only those for the files in scope:

- [readme.md](references/readme.md): header block shared by every README
- [contributing.md](references/contributing.md)
- [agents-md.md](references/agents-md.md)
- [assets.md](references/assets.md): when creating a banner or logo
- [uni-helper.md](references/uni-helper.md): overrides for repos in the `uni-helper` org

## Evidence

Run the check script next to this file by its absolute path, with `node` or `bun`:

```bash
node <skill-dir>/scripts/check.mjs <repo-root>
```

It checks local links and anchors, package-manager commands against `scripts`, badge and asset URLs, bilingual pairs and asset sizes. Confirm each finding before acting on it. It reads npm manifests only, so check other ecosystems' commands by hand.

Then verify what the script can't: prose, versions, snippets and behavioral claims against their sources, and external links by opening them.

## Done

The requested files are written with no confirmed script finding left, or the findings are reported by severity with `file:line`. Also report the sections left out and why, jsDelivr URLs waiting for the first push, and anything only the user can supply, such as a funding or docs-site URL.
