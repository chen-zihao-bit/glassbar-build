# iOS build guide

This explains how the iOS workflow produces an installable IPA **without a Mac
and without a paid Apple Developer account**.

## The core idea

You cannot code-sign on GitHub Actions without an Apple Developer certificate.
So instead of signing in CI, we build an **unsigned** app and let **Sideloadly**
do the signing on your Windows machine with your free Apple ID.

The workflow:

1. `flutter build ios --release --no-codesign` produces `Runner.app`.
2. We wrap `Runner.app` in a `Payload/` folder and zip it into a `.ipa`.
3. The `.ipa` is uploaded as a workflow artifact.
4. You download it and sideload it with Sideloadly.

This is fully free and requires no certificates in CI.

## Triggering a build

**Automatic:** every push to `main` (except doc-only changes) runs the workflow.

**Manual:** Actions → **iOS Build (Unsigned IPA)** → **Run workflow**. You can
choose the Flutter channel and build mode (`release` / `profile` / `debug`).

## What the workflow does

| Step                | Purpose                                                |
| ------------------- | ------------------------------------------------------ |
| Checkout            | Pulls your source                                      |
| Select Xcode        | Pins a stable Xcode line                               |
| Setup Flutter       | Installs the chosen channel, caches the SDK            |
| Cache pub / Pods    | Speeds up repeat builds                                |
| `flutter pub get`   | Resolves dependencies                                  |
| `flutter analyze`   | Static analysis gate                                   |
| `flutter test`      | Runs tests if any exist                                |
| Read version        | Reads `VERSION` for artifact naming                    |
| Build iOS           | `flutter build ios --release --no-codesign`            |
| Package IPA         | Zips `Runner.app` into `Payload/` → `.ipa`             |
| Upload artifact     | Publishes `app-<version>-<run>.ipa`                    |

## Downloading the IPA

1. Open the **Actions** tab.
2. Click the most recent **iOS Build** run.
3. Scroll to **Artifacts**.
4. Download `app-<version>-<run>.ipa` (it arrives as a `.zip` — unzip to get the `.ipa`).

> GitHub always wraps artifacts in a `.zip`. Unzip once and you'll find the
> `.ipa` inside.

## Build modes

- **release** — optimized, smallest, what you normally sideload.
- **profile** — for performance profiling.
- **debug** — includes the debug runtime; larger, only for debugging.

## Cost awareness

macOS runners bill **10× minutes**. The workflow:

- Skips runs on doc-only changes (`paths-ignore`).
- Cancels superseded runs (`concurrency` + `cancel-in-progress`).
- Has a 45-minute `timeout-minutes` safety cap.

See [troubleshooting](troubleshooting.md) if a build fails.
