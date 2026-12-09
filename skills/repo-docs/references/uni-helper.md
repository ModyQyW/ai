# uni-helper org overrides

Read this only when the repo belongs to the `uni-helper` GitHub org (the
`<org>` in its remote URL or `package.json` `repository`). These rules sit on
top of [readme.md](readme.md); everything not mentioned here follows it.

## README badge colors

Every **row-1** badge URL (License, Stars, registry badges) appends
`labelColor=005947&color=eee` after `style`:

```
https://img.shields.io/github/stars/uni-helper/eslint-config?style=for-the-badge&labelColor=005947&color=eee
https://vsmarketplacebadges.dev/version-short/uni-helper.uni-app-schemas-vscode.svg?style=for-the-badge&labelColor=005947&color=eee
```

Use `labelColor`/`color`, not the older `colorA`/`colorB`: shields.io accepts
both, but `vsmarketplacebadges.dev` ignores `colorA`/`colorB`.

**Row 2** (people badges) is not affected — it keeps plain `blue`.

## Check

- A row-1 badge without `labelColor=005947&color=eee` is a finding.
- `colorA`/`colorB` on any badge is a finding — the marketplace badges render
  with default colors.
