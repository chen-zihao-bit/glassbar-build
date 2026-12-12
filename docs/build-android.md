# Android build guide

The Android workflow builds both a **release APK** (split per ABI) and an
**App Bundle (AAB)** on a free `ubuntu-latest` runner.

## Triggering a build

**Automatic:** every push to `main` (except doc-only changes).

**Manual:** Actions → **Android Build (APK + AAB)** → **Run workflow**.

## Outputs

| Artifact                          | Use                                              |
| --------------------------------- | ------------------------------------------------ |
| `app-armeabi-v7a-release.apk`     | Older 32-bit ARM devices                         |
| `app-arm64-v8a-release.apk`       | Most modern devices (install this for sideload)  |
| `app-x86_64-release.apk`          | Emulators / x86 devices                          |
| `app-release.aab`                 | Upload to Google Play                            |

`--split-per-abi` produces smaller, per-architecture APKs. For a single
universal APK instead, change the build step to `flutter build apk --release`.

## Signing

By default Flutter signs the release build with the **debug keystore**, which is
fine for sideloading and internal testing. It is **not** acceptable for the
Play Store.

To sign with a real key in CI:

1. Generate a keystore locally:
   ```powershell
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Base64-encode it and add these GitHub secrets:
   - `KEYSTORE_BASE64`
   - `KEYSTORE_PASSWORD`
   - `KEY_ALIAS`
   - `KEY_PASSWORD`
3. In the workflow, before the build step, decode the keystore and write
   `android/key.properties`:
   ```yaml
   - name: Decode keystore
     run: |
       echo "${{ secrets.KEYSTORE_BASE64 }}" | base64 -d > android/app/upload-keystore.jks
       cat > android/key.properties <<EOF
       storePassword=${{ secrets.KEYSTORE_PASSWORD }}
       keyPassword=${{ secrets.KEY_PASSWORD }}
       keyAlias=${{ secrets.KEY_ALIAS }}
       storeFile=upload-keystore.jks
       EOF
   ```
4. Configure `android/app/build.gradle` to read `key.properties` (see the
   [Flutter signing docs](https://docs.flutter.dev/deployment/android#signing-the-app)).

`key.properties` and `*.jks` are already in `.gitignore`.

## Installing an APK directly

- **adb:** `adb install app-arm64-v8a-release.apk`
- **On-device:** copy the APK to the phone and open it (enable
  "Install unknown apps" for your file manager).

## Caching

Gradle caches (`~/.gradle/caches`, `~/.gradle/wrapper`) and pub packages are
cached to speed up repeat builds.
