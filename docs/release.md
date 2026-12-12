# Release guide

How to cut a versioned release using this template.

## Versioning model

- `VERSION` holds the human version (e.g. `1.2.3`). It is the single source of
  truth for artifact names.
- `pubspec.yaml` holds `version: 1.2.3+45` where `+45` is the build number.
- `CHANGELOG.md` follows [Keep a Changelog](https://keepachangelog.com/).
- We follow [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.

## 1. Bump the version

Use the helper script (Git Bash on Windows, or any bash shell):

```bash
./scripts/bump_version.sh 1.2.3
```

This updates `VERSION`, the `version:` line in `pubspec.yaml` (incrementing the
build number), and inserts a dated section into `CHANGELOG.md`.

To bump manually instead, edit `VERSION` and `pubspec.yaml` and move items from
`## [Unreleased]` into a new `## [1.2.3] - YYYY-MM-DD` section in `CHANGELOG.md`.

## 2. Commit and tag

```bash
git add VERSION pubspec.yaml CHANGELOG.md
git commit -m "Release v1.2.3"
git tag v1.2.3
git push origin main --tags
```

The push to `main` triggers the iOS and Android builds.

## 3. Collect artifacts

When the workflows finish, download from the run page:

- `app-1.2.3-<run>.ipa`
- `android-apk-1.2.3-<run>` (contains the per-ABI APKs)
- `android-aab-1.2.3-<run>` (the AAB)

## 4. Create the GitHub Release

1. GitHub → **Releases → Draft a new release**.
2. Choose the `v1.2.3` tag.
3. Title: `v1.2.3`.
4. Copy `RELEASE_NOTES_TEMPLATE.md`, fill it in, and paste it as the description.
5. Attach the downloaded `.ipa`, `.apk`, and `.aab` files so users can download
   them directly from the release (artifacts alone expire after 14 days; release
   assets do not).
6. Publish.

## Retention reminder

Workflow **artifacts** are deleted after 14 days (`retention-days: 14`). Attach
the binaries you care about to a **GitHub Release** for permanent storage on the
free tier.
