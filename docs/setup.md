# Setup guide

This guide gets you from "empty template" to "first green build" on Windows.

## Prerequisites

- A free **GitHub** account.
- **Flutter** SDK (stable) installed locally — [flutter.dev/docs/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows).
- **Git** for Windows.
- A free **Apple ID** (for Sideloadly later).
- **Sideloadly** — [sideloadly.io](https://sideloadly.io/) (free).

Verify Flutter locally:

```powershell
flutter --version
flutter doctor
```

## 1. Create your repo from the template

On GitHub, open this template repository and click
**Use this template → Create a new repository**. Give it a name and create it.

Then clone it:

```powershell
git clone https://github.com/<you>/<your-repo>.git
cd <your-repo>
```

## 2. Add your Flutter app

If the repository does not yet contain a Flutter app (no `pubspec.yaml`),
generate one in place:

```powershell
flutter create .
```

This adds the `ios/`, `android/`, `lib/`, and `test/` directories that the
workflows expect. If you already have an app, just copy it in — keep the
`.github/`, `docs/`, `VERSION`, and other template files.

> Set your bundle identifier now: edit `ios/Runner.xcodeproj` (via
> `flutter create --org com.yourcompany .`) or change it later in Xcode/Android
> Studio. The default `com.example.*` works for sideloading but should be made
> unique.

## 3. Set the version

The `VERSION` file is the single source of truth used to name build artifacts.
Keep it in sync with `pubspec.yaml`:

```text
# VERSION
1.0.0
```

```yaml
# pubspec.yaml
version: 1.0.0+1
```

Use `scripts/bump_version.sh` to update both at once (see the
[release guide](release.md)).

## 4. Configure local environment (optional)

```powershell
Copy-Item .env.example .env
```

Edit `.env` for local development. **Never commit real secrets** — `.env` is
git-ignored. For CI secrets, use **Settings → Secrets and variables → Actions**.

## 5. Push and watch the build

```powershell
git add .
git commit -m "Initial app from template"
git push origin main
```

Open the **Actions** tab on GitHub. Both **iOS Build** and **Android Build**
run automatically. When they finish, download the artifacts from the run page.

## 6. Next steps

- [Build iOS](build-ios.md)
- [Install with Sideloadly](sideloadly.md)
- [Troubleshooting](troubleshooting.md)
