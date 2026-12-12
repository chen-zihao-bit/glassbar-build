# Troubleshooting

Common failures and how to fix them. Grouped by stage.

## Workflow / general

### "No such file or directory: pubspec.yaml" or build does nothing
The repo has no Flutter app yet. Run `flutter create .` at the repo root and
push again. See [setup.md](setup.md).

### Workflow didn't trigger on push
- You pushed to a branch other than `main`. The triggers target `main`.
- Your change only touched docs/markdown — `paths-ignore` skips those. Use
  **Run workflow** (manual dispatch) to force a build.

### "Resource not accessible by integration" / permission errors
The workflow uses `permissions: contents: read`. If you add steps that create
releases or push commits, raise the permission (e.g. `contents: write`) for that
job only.

### Out of free minutes
macOS minutes count **10×**. Reduce iOS builds: rely on `workflow_dispatch`
instead of every push, or temporarily comment out the `push` trigger in
`ios-build.yml`.

## iOS

### `flutter build ios` fails with code-signing errors
Make sure the build uses `--no-codesign` (it does by default in this template).
If you added an Xcode signing config, remove it or it will demand a certificate.

### "Runner.app not found"
The build failed earlier. Read the **Build iOS** step log. Common causes:
CocoaPods version mismatch, a plugin that needs a newer iOS deployment target,
or a Swift/Xcode incompatibility. Try bumping the iOS deployment target in
`ios/Podfile` (e.g. `platform :ios, '13.0'`).

### CocoaPods errors ("CDN not available", "Unable to find a specification")
Clear the Pods cache by changing the cache key, or add a step:
```yaml
- run: cd ios && pod repo update && pod install
```

### IPA installs but app won't open
This is signing, not the build. The free-Apple-ID certificate expired (7-day
limit) or you exceeded 3 sideloaded apps. Re-run Sideloadly. See
[sideloadly.md](sideloadly.md).

### Artifact is a `.zip`, not an `.ipa`
GitHub always wraps artifacts in a `.zip`. Unzip it once to get the `.ipa`.

## Android

### Gradle "Could not determine java version" / Java errors
The workflow pins Temurin **17**, which current Flutter requires. If you need a
different JDK, change `JAVA_VERSION` in `android-build.yml`.

### `Execution failed for task ':app:lintVitalRelease'`
Lint flagged an issue. Either fix it or add to `android/app/build.gradle`:
```gradle
android {
  lintOptions { checkReleaseBuilds false }
}
```

### APK won't install on device
Use the `arm64-v8a` APK for modern phones. Enable "Install unknown apps" for
your file manager. The debug-signed release is fine for sideloading.

## Tests / analysis

### `flutter analyze` fails the build
Fix the reported issues, or relax rules in `analysis_options.yaml`. To make
analysis non-blocking (not recommended), add `continue-on-error: true` to the
Analyze step.

### `flutter test` fails or no tests
The template skips the test step when no `*_test.dart` files exist. If you have
failing tests, fix them — or to unblock a build, mark the step
`continue-on-error: true`.

## Caching

### Builds are slow / cache not hit
Cache keys are derived from `pubspec.lock`, `Podfile.lock`, and gradle files.
The **first** build on a new lockfile is always a cache miss. Commit your
lockfiles so keys are stable across runs.

### Stale cache causing weird failures
Bump the cache key (e.g. add `-v2` to the `key:` string) to invalidate it.
