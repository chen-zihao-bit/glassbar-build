# Installing the IPA with Sideloadly

[Sideloadly](https://sideloadly.io/) is a free tool (Windows & macOS) that signs
an IPA with your **free Apple ID** and installs it onto your iPhone/iPad over
USB or Wi-Fi. No paid Apple Developer account needed.

## What you need

- A Windows PC with **iTunes** installed (Sideloadly uses Apple's drivers).
  Install the **non-Microsoft-Store** version of iTunes from apple.com, or
  install **iCloud + Apple Application Support** as Sideloadly recommends.
- **Sideloadly** installed from [sideloadly.io](https://sideloadly.io/).
- Your iPhone/iPad and a USB cable.
- A free Apple ID (use a throwaway one if you prefer — sideloading uses your
  Apple ID password or an app-specific password).
- The `app-<version>-<run>.ipa` downloaded from the GitHub Actions artifact
  (unzip the artifact `.zip` to get the `.ipa`).

## Steps

1. **Connect** your iPhone via USB and tap **Trust** on the device.
2. **Open Sideloadly.** It should detect your device in the top dropdown.
3. **Drag the `.ipa`** onto the Sideloadly window (or browse to it).
4. Enter your **Apple ID** in the Apple account field.
5. Click **Start**. Enter your Apple ID password (or an app-specific password if
   you use two-factor authentication — generate one at
   [appleid.apple.com](https://appleid.apple.com/)).
6. Wait for "Installation complete."

## First launch: trust the developer

The app is signed with a **personal development certificate**, so iOS won't run
it until you trust it:

1. On the device: **Settings → General → VPN & Device Management**.
2. Tap your Apple ID under **Developer App**.
3. Tap **Trust**.
4. Launch the app.

## Free Apple ID limits (important)

| Limit                  | Free Apple ID                          |
| ---------------------- | -------------------------------------- |
| Certificate validity   | **7 days** — app stops opening after   |
| Apps per device        | **3** sideloaded apps at a time        |
| App IDs per week        | 10 new app IDs per 7 days             |

When the app expires after 7 days, just re-run Sideloadly with the same IPA to
refresh it. Sideloadly's **"Enable WiFi installs"** plus its scheduled re-sign
features can automate refreshes while the PC and phone are on the same network.

## Troubleshooting

- **"Unable to install" / provisioning errors:** make sure the bundle ID is
  unique and you have fewer than 3 sideloaded apps installed.
- **Device not detected:** reinstall the apple.com version of iTunes (not the
  Store version) so Apple Mobile Device drivers are present.
- **2FA error:** create an app-specific password and use that instead of your
  main password.
- See [troubleshooting.md](troubleshooting.md) for more.
