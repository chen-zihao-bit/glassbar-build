# Flutter App Template — iOS IPA + Android build on free GitHub Actions

A reusable **GitHub repository template** for Flutter projects, designed for
developers on **Windows (no Mac)** who want to build a real **iOS `.ipa`** in the
cloud and install it with **Sideloadly** — using only the **free** GitHub Actions
tier and a **free** Apple ID.

> Clone this template once, drop in your Flutter app, push to `main`, and download
> ready-to-install build artifacts. No paid Apple Developer account, no Mac, no
> paid CI service.

---

## What you get

| Feature                          | Detail                                                       |
| -------------------------------- | ------------------------------------------------------------ |
| 🍎 iOS build                     | Unsigned `.ipa` built on a macOS runner, signed by Sideloadly|
| 🤖 Android build                 | Release APK (split per ABI) + AAB                            |
| ⚡ Caching                        | Flutter SDK, pub packages, CocoaPods, Gradle                 |
| 🎛️ Manual + auto triggers        | `push` to `main` and `workflow_dispatch`                     |
| 💵 Free-tier friendly            | Concurrency cancel, timeouts, capped artifact retention      |
| 📄 Versioning                    | `VERSION` file + `CHANGELOG.md` + release notes template     |
| 📚 Docs                          | Setup, iOS build, Android build, Sideloadly, release, troubleshooting |

---

## Quick start

1. Click **Use this template → Create a new repository** on GitHub.
2. Clone your new repo on Windows.
3. Populate it with a Flutter app (if the repo is empty):
   ```powershell
   flutter create .
   ```
4. Edit `VERSION` and `pubspec.yaml` to set your version.
5. Commit and push to `main`. The iOS and Android workflows run automatically.
6. Open the **Actions** tab → pick the run → download the artifact:
   - iOS: `app-<version>-<run>.ipa`
   - Android: `android-apk-…` and `android-aab-…`
7. Install the IPA with **Sideloadly** (see [docs/sideloadly.md](docs/sideloadly.md)).

You can also trigger a build manually from **Actions → iOS Build → Run workflow**.

---

## Repository layout

```text
flutter-app-template/
├── .github/
│   └── workflows/
│       ├── ios-build.yml         # Unsigned IPA on macOS runner
│       └── android-build.yml     # APK (split per ABI) + AAB
├── docs/
│   ├── setup.md                  # First-time setup
│   ├── build-ios.md              # How iOS build works
│   ├── build-android.md          # How Android build works
│   ├── sideloadly.md             # Install the IPA on a real device
│   ├── release.md                # Cutting a versioned release
│   └── troubleshooting.md        # Common errors and fixes
├── scripts/
│   └── bump_version.sh           # Bump VERSION + pubspec + changelog
├── .env.example                  # Sample environment variables
├── .gitignore
├── VERSION                       # Single source of truth for app version
├── CHANGELOG.md
├── RELEASE_NOTES_TEMPLATE.md
└── README.md
```

---

## Documentation

- [Setup guide](docs/setup.md)
- [iOS build guide](docs/build-ios.md)
- [Android build guide](docs/build-android.md)
- [Install IPA with Sideloadly](docs/sideloadly.md)
- [Release guide](docs/release.md)
- [Troubleshooting](docs/troubleshooting.md)

---

## Bundled Claude skill: UI/UX

This template ships the [`ui-ux-pro-max`](.claude/skills/ui-ux-pro-max/SKILL.md)
Claude skill — a priority-ordered UI/UX rule system (accessibility, touch,
motion, typography, navigation, forms, and a pre-delivery checklist) that covers
Flutter. Claude Code auto-discovers it from `.claude/skills/`, so any UI work in
a repo created from this template gets design guidance for free. See
[.claude/skills/README.md](.claude/skills/README.md) for attribution and license
(MIT, © NextLevelBuilder).

---

## Free-tier notes

- **macOS minutes cost 10×** against your free GitHub Actions quota. The free
  plan gives 2,000 minutes/month, so a macOS minute "costs" 10 — budget roughly
  ~200 macOS build-minutes/month. The iOS workflow ignores doc-only changes and
  cancels superseded runs to conserve minutes.
- No paid services are used anywhere in this template.
- Sideloaded apps signed with a free Apple ID **expire after 7 days** and are
  limited to 3 apps per device. Re-run Sideloadly to refresh.

## License

MIT — see below. Replace with your project's license as needed.
