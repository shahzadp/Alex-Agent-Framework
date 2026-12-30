# Tinydroid Pre-Phone Smoke Test

Mandatory step before sending an Android APK to the itel S25. Tinydroid runs
Android 11 apps in one process on Windows without a virtual machine, so a debug
build can be checked in seconds instead of waiting for a phone round-trip.

## Setup (once)

1. Download `tinydroid-v0.11.5.zip` from
   https://github.com/zhinea/tinydroid/releases/tag/v0.11.5
   into `D:\dev\Installers\tinydroid-v0.11.5\` and unpack the whole folder into
   `D:\dev\BuildTools\tinydroid\` (so `image\` sits beside the `.exe`).
2. Verify the ZIP with `SHA256SUMS` from the same release. The Windows exe is
   unsigned; Defender may report `Trojan:Script/Wacatac.B!ml` as a heuristic.
3. Do not use `--serve` or CI with it unless you hold a commercial license.
   Tinydroid is PolyForm Noncommercial 1.0.0 (contact fadla@biome.id for
   business use). Telemetry is off via `--no-stats` in the shared script.

## Run

Every Android project has `scripts\tinydroid-smoke.ps1`:

```powershell
powershell -NoProfile -File scripts\tinydroid-smoke.ps1
powershell -NoProfile -File scripts\tinydroid-smoke.ps1 -Tap "360 640"
```

It builds the debug APK if needed, runs Tinydroid headlessly, saves a PNG
screenshot, `tinydroid.log` and `result.txt` under
`D:\dev\Scratch\tinydroid-smoke\<project>-<timestamp>\`, and fails on crashes.
The shared implementation is `scripts/tinydroid-smoke.ps1` in this framework.

The script sets `TINYDROID_BROWSER` to Edge. On this machine Vivaldi is
auto-detected as the WebView engine and renders WebView pages black; Edge
renders them correctly. Do not unset this without checking the screenshot.

## What it verifies

- Debug APK installs and launches without a fatal exception or missing
  `arm64-v8a` library.
- First screen renders (visual check of the saved PNG).
- Memory use (`mem` line) and `logcat`-style errors up to the chosen wait.
- Optional scripted taps, swipes and screenshots on **debuggable** builds.

## What it does NOT replace

- The release build (`:app:assembleRelease`) is still mandatory.
- The owner's confirmation on the itel S25 is still mandatory before publish.
- No JDWP debugger, no Google services, no camera/mic/GPS/Bluetooth/NFC/USB,
  no background services or alarms, no Vulkan, no 32-bit native libraries,
  one app at a time, Android 11 / API 30 only, and WebView comes from the PC's
  Chrome/Edge. ARM64 app code shares the process with the runtime, so treat
  Tinydroid as a development tool, not a malware sandbox.

Full release procedure: [`android-release.md`](android-release.md).
