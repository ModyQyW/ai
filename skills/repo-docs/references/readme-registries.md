# README — non-npm registry badges

Row-1 registry badges; the body comes from
[readme-package.md](readme-package.md#single-package-body).

crates.io:

```html
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/v/<crate>?style=for-the-badge" alt="Version"></a>
<a href="https://crates.io/crates/<crate>"><img src="https://img.shields.io/crates/d/<crate>?style=for-the-badge" alt="Downloads"></a>
```

PyPI:

```html
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/v/<package>?style=for-the-badge" alt="Version"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/pyversions/<package>?style=for-the-badge" alt="Python Versions"></a>
<a href="https://pypi.org/project/<package>/"><img src="https://img.shields.io/pypi/dm/<package>?style=for-the-badge" alt="Downloads"></a>
```

Go (`<module>` is the full import path; no download count exists; the
pkg.go.dev badge ignores `style`, so accept the mismatch or drop it; never
add goreportcard — it's retired):

```html
<a href="https://pkg.go.dev/<module>"><img src="https://pkg.go.dev/badge/<module>.svg" alt="Go Reference"></a>
<a href="https://github.com/<org>/<repo>/tags"><img src="https://img.shields.io/github/v/tag/<org>/<repo>?sort=semver&style=for-the-badge" alt="Version"></a>
<a href="https://github.com/<org>/<repo>/blob/<default-branch>/go.mod"><img src="https://img.shields.io/github/go-mod/go-version/<org>/<repo>?style=for-the-badge" alt="Go Version"></a>
```
