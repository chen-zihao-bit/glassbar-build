# Changelog

All notable changes to this project are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

### Changed

### Fixed

## [1.0.0] - 2026-01-01

### Added

- Initial Flutter CI/CD template.
- GitHub Actions workflow to build an unsigned iOS IPA on a macOS runner.
- GitHub Actions workflow to build Android APK (split per ABI) and AAB.
- Caching for the Flutter SDK, pub packages, CocoaPods, and Gradle.
- `VERSION` file as the single source of truth for the app version.
- Documentation: setup, iOS build, Android build, Sideloadly install,
  release process, and troubleshooting guides.
- `.env.example` with sample environment variables.

[Unreleased]: https://github.com/OWNER/REPO/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/OWNER/REPO/releases/tag/v1.0.0
