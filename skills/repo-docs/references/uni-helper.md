# uni-helper org overrides

Only for repos in the `uni-helper` GitHub org; everything else follows
[readme.md](readme.md).

## README badge colors

Every row-1 badge (License, Stars, registry) appends
`labelColor=005947&color=eee` after `style`:

```
https://img.shields.io/github/stars/uni-helper/eslint-config?style=for-the-badge&labelColor=005947&color=eee
https://vsmarketplacebadges.dev/version-short/uni-helper.uni-app-schemas-vscode.svg?style=for-the-badge&labelColor=005947&color=eee
```

Not `colorA`/`colorB` — `vsmarketplacebadges.dev` ignores them. Row 2 keeps
plain `blue`.

## Check

- A row-1 badge without `labelColor=005947&color=eee`.
- `colorA`/`colorB` on any badge.
