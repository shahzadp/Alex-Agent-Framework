# Android Release Workflow

Applies to every Android project (Gradle, Kotlin/Java, Compose or WebView).

## Devices

| Device | KDE Connect ID | Purpose |
|---|---|---|
| itel S25 | `3c554be583dc4c8cab3e1acefb2887b6` | Owner's test phone; also paired over LAN |

Check reachability first if needed: `kdeconnect-cli -l`.

## Step-by-step

### 1. Version bump

In `app/build.gradle.kts`, increment `versionCode` and set `versionName` to the
new release (e.g. `versionCode = 48`, `versionName = "1.43"`).

### 2. Release build (always release, never debug only)

```powershell
.\gradlew.bat :app:assembleRelease
```

- Wait for `BUILD SUCCESSFUL`.
- If R8/ProGuard is enabled, confirm any `@JavascriptInterface` bridge classes
  are kept (the release build itself is the check).
- Artifact: `app\build\outputs\apk\release\app-release.apk`.

Record `Get-Item app\build\outputs\apk\release\app-release.apk | Select-Object FullName,Length,LastWriteTime`.

### 3. Tinydroid smoke test (mandatory, before the phone)

Run the debug build through Tinydroid for a fast first pass:

```powershell
powershell -NoProfile -File scripts\tinydroid-smoke.ps1
```

Check the saved screenshot and `result.txt` in
`D:\dev\Scratch\tinydroid-smoke\<project>-<timestamp>\`. Fix any crash,
blank screen or error before continuing. See
[`tinydroid-smoke.md`](tinydroid-smoke.md) for setup, limits and licensing.
This complements, and never replaces, the release build or the phone check.

### 4. Send to the phone for testing

```powershell
kdeconnect-cli -d 3c554be583dc4c8cab3e1acefb2887b6 --share app\build\outputs\apk\release\app-release.apk
```

Or: `powershell -NoProfile -File D:\GitHub-Projects\Alex-Agent-Framework\scripts\send-apk-to-phone.ps1 -ApkPath app\build\outputs\apk\release\app-release.apk`

Tell the owner the APK was sent and what to check. **Stop here.**

### 5. Wait for explicit confirmation

Do **not** commit, push, tag or publish until the owner replies that the build
is good (or reports issues). If issues are reported:

1. Fix the root cause.
2. Re-run `:app:assembleRelease`.
3. Resend the new APK via KDE Connect.
4. Repeat from step 3 (smoke test), then step 4 (send to phone).

### 6. Commit, push, tag

```powershell
git status --short
git add -A
git commit -m "<clear summary of user-visible changes>"
git push origin main
git tag vX.Y
git push origin vX.Y
```

### 7. Publish the GitHub release with the exact tested APK

Write notes to a UTF-8 file first (avoids PowerShell quote mangling), then:

```powershell
gh release create vX.Y app/build/outputs/apk/release/app-release.apk --title "<App> X.Y" --notes-file <notes.md>
```

If the release already exists as a draft (e.g. an upload was interrupted):

```powershell
gh release upload vX.Y app/build/outputs/apk/release/app-release.apk --clobber
```

### 8. Verify

```powershell
gh release view vX.Y --json tagName,name,isDraft,url,assets
```

Check: `isDraft: false`, one asset `app-release.apk` with `state: uploaded`
and the exact byte size of the APK sent to the phone.

## Common pitfalls

- **Encoding corruption:** never use bare `Get-Content` + rewrite on HTML/JS/CSS
  assets. See `encoding-safety.md`.
- **Compose ripples:** use `Modifier.clickable(interactionSource = ..., indication = null)`
  for game canvas taps; nested clickables on overlays should be siblings, not
  ancestors, or one tap fires multiple effects.
- **File encoding of PowerShell scripts:** keep `.ps1` ASCII-only.
- **Stale artifact:** any edit after sending to the phone requires a rebuild and
  a resend before publishing.
