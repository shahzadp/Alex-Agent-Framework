# Alex Agent Framework

Universal rules, workflows, templates and helper scripts for every app/site project
owned by Alex. The goal: a new AI session starts with the full workflow already in
context, so habits never have to be re-explained.

## How a session picks this up

1. `C:\Users\Sikander Pc\.config\opencode\AGENTS.md` is loaded automatically by
   every OpenCode session on this machine. It contains the short universal rules
   and points to this repo.
2. Every project also has its own `AGENTS.md` generated from
   [`TEMPLATES/AGENTS.md`](TEMPLATES/AGENTS.md), carrying the same baseline plus
   project-specific build/release details.
3. Full procedures live here under `WORKFLOWS/`, and runnable helpers under
   `scripts/`.

## Contents

| File | Purpose |
|---|---|
| [`UNIVERSAL_RULES.md`](UNIVERSAL_RULES.md) | All universal habits in one place: storage, encoding, builds, testing, publishing, GitHub hygiene |
| [`WORKFLOWS/android-release.md`](WORKFLOWS/android-release.md) | Tinydroid smoke -> release APK -> itel S25 via KDE Connect -> user confirmation -> tag + GitHub release |
| [`WORKFLOWS/tinydroid-smoke.md`](WORKFLOWS/tinydroid-smoke.md) | Mandatory pre-phone Tinydroid debug smoke test on Windows (setup, limits, licensing) |
| [`WORKFLOWS/web-github-pages.md`](WORKFLOWS/web-github-pages.md) | Build, verify, push and confirm a GitHub Pages deploy |
| [`WORKFLOWS/encoding-safety.md`](WORKFLOWS/encoding-safety.md) | How to edit files without corrupting UTF-8 (and how to repair it) |
| [`TEMPLATES/AGENTS.md`](TEMPLATES/AGENTS.md) | Copy into any new project; fill in the project block |
| `scripts/tinydroid-smoke.ps1` | Run a debug APK in Tinydroid, capture screenshot/log and fail on crashes |
| `scripts/send-apk-to-phone.ps1` | Share a release APK with the itel S25 over KDE Connect |
| `scripts/verify-utf8.ps1` | Scan text files for double-encoded UTF-8 mojibake |
| `scripts/publish-android-release.ps1` | Tag + `gh release create` with the exact built APK |

## Golden rule

**Never publish before the owner has tested the exact artifact on their phone.**
Tinydroid smoke -> build release -> send -> wait for explicit confirmation ->
commit/push/tag/publish.
