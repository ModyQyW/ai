# Assets

Root `banner.svg` (1280×320) and `logo.svg` (256×256) unless the user says
otherwise.

1. Existing assets stay untouched unless the user asks to replace them.
2. Missing or replaced assets: first ask the user to confirm style, subject,
   colors and any text, with concrete proposals. Never generate unconfirmed.
3. Hand-write true vector SVG (`<rect>`, `<path>`, gradients, `<text>` in
   `sans-serif`) on the exact `viewBox` (`0 0 1280 320` / `0 0 256 256`).
4. **baoyu-image-gen** only drafts a look (`--size 1280x320` /
   `--size 256x256`; pad a 4:1 banner if the provider caps at 3:1); then
   recreate it as vector. Never ship a raster inside an SVG (base64
   `<image>`) unless the user accepts it.
5. README references them via jsDelivr:
   `https://cdn.jsdelivr.net/gh/<org>/<repo>@<branch-or-tag>/banner.svg`
   (`@main` branch, `@v1.2.3` tag). Before the first push the CDN 404s: use
   relative paths and say so in the handoff.
