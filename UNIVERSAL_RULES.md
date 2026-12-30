# Universal Rules

These rules apply to **every** project (Android, web, desktop, scripts) unless a
project's own `AGENTS.md` explicitly overrides one of them.

## 1. Machine storage (hard rules)

- **Never install anything under `C:`** - no packages, tools, SDKs, toolchains,
  extensions or global binaries. `C:` is nearly full.
- **Never download installers to `C:`** - use `D:\dev\Installers`.
- **Never create a project, clone or virtualenv on `C:`** - projects live in
  `D:\GitHub-Projects` or `D:\dev\Projects`; throwaway work goes in
  `D:\dev\Scratch`.
- **Always pass an explicit `D:` destination** when a package manager supports
  one (`--target`, `--location`, `--prefix`, `--tool-path`).

| Kind | Location |
|---|---|
| Compilers / toolchains / build tools | `D:\dev\BuildTools\` |
| Mobile / platform SDKs | `D:\dev\SDKs\` |
| Long-running servers / services | `D:\dev\Services\` |
| Offline installer archives | `D:\dev\Installers\` |
| Throwaway scripts / experiments | `D:\dev\Scratch\` |
| GitHub projects | `D:\GitHub-Projects\` |

Toolchains are already pointed at `D:` via `CARGO_HOME`, `RUSTUP_HOME`,
`GRADLE_USER_HOME`, `MAVEN_HOME`, `ANDROID_HOME`, `NPM_CONFIG_PREFIX`. Do not use
`winget` or `chocolatey` (no relocatable default); prefer `scoop` with
`SCOOP=D:\dev\BuildTools\scoop` or a manual install under `D:\dev\BuildTools\`.

A hook in `%USERPROFILE%\.minimax\hooks.json` blocks C: installs. If a command is
blocked, **do not retry it as-is** - redirect to `D:\dev` and run again.

## 2. UTF-8 encoding safety (critical on Windows PowerShell)

- **Never** read a UTF-8 file with bare `Get-Content` and then write it back with
  `Set-Content` or `[IO.File]::WriteAllLines`. Windows PowerShell 5.1 defaults
  to Windows-1252, so every non-ASCII character gets double-encoded into
  gibberish (`Ã¢â‚¬Â`, `ÃƒÂ¢...`). Repeated passes stack layers.
- Use `[IO.File]::ReadAllText($path, [Text.UTF8Encoding]::new($false, $true))`
  and `[IO.File]::WriteAllText($path, $text, [Text.UTF8Encoding]::new($false))`,
  or `Get-Content -Encoding UTF8` / `Set-Content -Encoding UTF8` (PowerShell 7).
- Keep `.ps1` scripts ASCII-only (PowerShell 5.1 parses them as ANSI).
- Prefer the dedicated `edit` tool for targeted changes and verify afterwards
  with `scripts/verify-utf8.ps1`. See [`WORKFLOWS/encoding-safety.md`](WORKFLOWS/encoding-safety.md).

## 3. Build verification level

- Android: always verify the **release** build (`.\gradlew.bat :app:assembleRelease`),
  never only `assembleDebug`. R8/minification and signing are part of what the
  owner tests; debug-only verification counts as unverified.
- Web/sites: always run the real production build and static checks, not just the
  dev server.
- The artifact sent to the phone / deployed is the **exact** artifact published.
  Rebuild after any change and resend; never publish a stale APK.
- A Tinydroid debug smoke test is required for Android projects before the
  release build is sent to the phone, but never replaces release verification.

## 4. Android test-and-release loop (non-negotiable)

1. Bump `versionCode` and `versionName` in `app/build.gradle.kts` when releasing.
2. `.\gradlew.bat :app:assembleRelease` - verify `BUILD SUCCESSFUL`.
3. Run `scripts\tinydroid-smoke.ps1` (Tinydroid on the debug build) and check
   the screenshot and `result.txt` for crashes or blank screens. Setup and
   limits: `WORKFLOWS/tinydroid-smoke.md`. Personal/noncommercial use only
   (PolyForm Noncommercial 1.0.0); no CI or automated farm use.
4. Send the built APK to the itel S25 via KDE Connect:
   `kdeconnect-cli -d 3c554be583dc4c8cab3e1acefb2887b6 --share <apk-path>`
   (`scripts/send-apk-to-phone.ps1` wraps this).
5. **Wait for the owner's explicit confirmation** that the app looks and works
   correctly. Do not push, tag or publish before that.
6. Fix anything reported, rebuild and resend; repeat until confirmed.
7. Only then: commit, `git push origin main`, `git tag vX.Y`,
   `git push origin vX.Y`, `gh release create vX.Y <same-apk>` with release notes,
   and verify the release is public with the APK uploaded.

Full details: [`WORKFLOWS/android-release.md`](WORKFLOWS/android-release.md).

## 5. Web / GitHub Pages workflow

1. Run the project's production build and verify output files exist.
2. Start a local preview / static check when useful; fix any issues first.
3. Commit and `git push origin main` (GitHub Pages workflow deploys from `main`
   or via `workflow_dispatch`).
4. Verify the GitHub Actions run succeeded and the live Pages URL serves the
   new build.

Full details: [`WORKFLOWS/web-github-pages.md`](WORKFLOWS/web-github-pages.md).

## 6. GitHub hygiene

- Keep a clean working tree at release time (`git status`).
- Write clear commit messages describing user-visible changes, not just filenames.
- Tag releases `vX.Y` matching `versionName` / release title.
- Release notes: version + versionCode, headline feature, concise bullet list,
  device requirements and install note.
- Use `gh release create` / `gh release view` and **verify** `isDraft: false`
  and the asset `state: uploaded` with the expected size.
- Never commit generated build outputs, local keystores, `keystore.properties`,
  `local.properties` or scratch scripts from `D:\dev\Scratch`.

## 7. Working style

- Preserve existing user work; investigate unfamiliar files before editing or
  deleting them.
- Match the surrounding code's structure, naming and style.
- Keep changes minimal and verifiable; report exact file paths and commands.
- When a bug is reported, reproduce/trace the root cause before patching rather
  than guessing, and confirm the fix with a real build.
