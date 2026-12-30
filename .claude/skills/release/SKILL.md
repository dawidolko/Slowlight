---
name: release
description: Publishes a version of Slowlight - checks, CHANGELOG, tag, the release built by GitHub Actions, and the website. Use for "release", "new version", "publish this".
---

# Release

1. CI on `main` is green. Download the `shots-*` artifacts of that run and look at every picture. A wallpaper that is missing, upside down or over the icons stops the release.
2. Choose the version by SemVer: a fix is a patch, a feature or a wallpaper is a minor, a changed setting or command is a major.
3. Set the version in `Cargo.toml` and in `site/src/data/site.js`, and move `Unreleased` in `CHANGELOG.md` under the version and today's date.
4. Commit, push, wait for CI and the website.
5. `git tag v<version> && git push origin v<version>`. The workflow `release.yml` builds the three archives and `SHA256SUMS.txt` and publishes them with the part of the CHANGELOG.
6. Download one archive from the release page, compare its checksum and run `slowlight version`.
7. If the look changed: `node .tools/readme/render.mjs`, commit the new pictures.

Commit messages are in English and carry no trailers of tools.
