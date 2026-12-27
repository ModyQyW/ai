# Banner and logo

`banner.svg` (`viewBox="0 0 1280 320"`) and `logo.svg` (`viewBox="0 0 256 256"`) at the repo root, unless the user says otherwise.

- Before generating anything, propose concrete style, subject, colors and text, and get the user's confirmation.
- Ship hand-written vector SVG. An image model such as `baoyu-image-gen` may draft a look to redraw as vector. Never embed a raster image unless the user accepts it.
- READMEs load them from `https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg`. That URL returns 404 until the file is pushed, so use relative paths before the first push and say so in the handoff.
