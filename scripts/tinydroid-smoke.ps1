param(
  [string]$ProjectDir = (Get-Location).Path,
  [string[]]$ApkCandidates = @(),
  [string]$BuildCommand = '',
  [string]$BuildWorkDir = '',
  [int]$WaitMs = 15000,
  [string]$Tap = '',
  [string]$TinydroidExe = 'D:\dev\BuildTools\tinydroid\tinydroid-v0.11.5.exe',
  [string]$Browser = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
  [string]$OutDir = 'D:\dev\Scratch\tinydroid-smoke',
  [switch]$NoBuild
)

$ErrorActionPreference = 'Stop'

# Tinydroid is free for personal/noncommercial use (PolyForm Noncommercial 1.0.0).
# Business use needs a paid license: https://github.com/zhinea/tinydroid
# This is a fast pre-phone smoke test on a debug (debuggable) APK. It does NOT
# replace the release build or the owner's confirmation on the itel S25.

if (-not (Test-Path -LiteralPath $TinydroidExe)) {
  throw "Tinydroid not found at $TinydroidExe. Download tinydroid-v0.11.5.zip from https://github.com/zhinea/tinydroid/releases and unpack into D:\dev\BuildTools\tinydroid"
}

$root = (Resolve-Path -LiteralPath $ProjectDir).Path
$name = (Split-Path -Path $root -Leaf)
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dir = Join-Path $OutDir "$name-$stamp"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$shot = Join-Path $dir 'screen.png'
$log = Join-Path $dir 'tinydroid.log'

if ($ApkCandidates.Count -eq 0) {
  $ApkCandidates = @(
    'app\build\outputs\apk\debug\app-debug.apk',
    'build\app\outputs\flutter-apk\app-debug.apk',
    'build\app\outputs\apk\debug\app-debug.apk',
    'android\app\build\outputs\apk\debug\app-debug.apk',
    'devTools\flutterbuilder\build\app\outputs\flutter-apk\app-debug.apk',
    'devTools\flutterbuilder\build\app\outputs\apk\debug\app-debug.apk'
  )
}

$apk = $null
foreach ($c in $ApkCandidates) {
  $p = Join-Path $root $c
  if (Test-Path -LiteralPath $p) {
    $apk = $p
    break
  }
}

if (-not $apk -and -not $NoBuild) {
  $work = if ($BuildWorkDir) { Join-Path $root $BuildWorkDir } else { $root }
  $cmd = $BuildCommand
  if (-not $cmd) {
    $gradle = Join-Path $work 'gradlew.bat'
    if (Test-Path -LiteralPath $gradle) { $cmd = '.\gradlew.bat :app:assembleDebug' }
  }
  if (-not $cmd) {
    throw "No debug APK found in $root. Pass -ApkPath/-ApkCandidates or run the project's debug build first."
  }
  Write-Host "Building debug APK: $cmd (in $work)"
  Push-Location -LiteralPath $work
  try {
    Invoke-Expression $cmd
    if ($LASTEXITCODE -ne 0) { throw "Debug build failed with exit code $LASTEXITCODE" }
  } finally {
    Pop-Location
  }
  foreach ($c in $ApkCandidates) {
    $p = Join-Path $root $c
    if (Test-Path -LiteralPath $p) { $apk = $p; break }
  }
}

if (-not $apk) {
  throw "Debug APK not found after build. Checked: $($ApkCandidates -join ', ')"
}

$apkFull = (Resolve-Path -LiteralPath $apk).Path
$item = Get-Item -LiteralPath $apkFull

# Tinydroid auto-detects Vivaldi here, whose WebView pages render black.
# Edge gives a working WebView engine; override -Browser if needed.
if ($Browser -and (Test-Path -LiteralPath $Browser)) {
  $env:TINYDROID_BROWSER = $Browser
}

$script = "wait $WaitMs"
if ($Tap) { $script += "; tap $Tap" }
$script += "; shot $shot; mem"

Write-Host ("Tinydroid smoke: {0} ({1} bytes)" -f $apkFull, $item.Length)
Write-Host ("Output: {0}" -f $dir)

# PowerShell 5.1 splits a variable that contains spaces into several
# arguments, so build the whole command line and let cmd.exe pass the
# --script string as one argument.
$cmdLine = '"' + $TinydroidExe + '" --no-stats --log 3 "' + $apkFull + '" --script "' + $script + '"'
# stderr of the exe becomes PowerShell ErrorRecords when piped, and with
# $ErrorActionPreference = 'Stop' that would abort the pipeline.
$prevEap = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
& cmd /c $cmdLine 2>&1 | Out-File -LiteralPath $log -Encoding utf8
$ErrorActionPreference = $prevEap
$exit = $LASTEXITCODE

# Read as UTF-8; never rewrite the log.
$text = [IO.File]::ReadAllText($log, [Text.UTF8Encoding]::new($false, $true))
$bad = @()
foreach ($line in ($text -split "`r?`n")) {
  if ($line -match 'FATAL EXCEPTION|Crash\(|UnsatisfiedLinkError|^error:|web: .*cannot|PackageParserException|Cannot install|cannot install|Requires newer sdk version') {
    $bad += $line.Trim()
  }
}

$summary = @(
  "Tinydroid smoke test - $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
  "Project: $name",
  "APK: $apkFull ($($item.Length) bytes)",
  "Tinydroid: $TinydroidExe",
  "Browser: $env:TINYDROID_BROWSER",
  "Script: $script",
  "Exit code: $exit",
  "Screenshot: $shot (exists: $(Test-Path -LiteralPath $shot))",
  "Log: $log",
  "Problems found: $($bad.Count)"
) + ($bad | ForEach-Object { "  - $_" })
[IO.File]::WriteAllText((Join-Path $dir 'result.txt'), ($summary -join "`r`n") + "`r`n", [Text.UTF8Encoding]::new($false))

$summary | ForEach-Object { Write-Host $_ }
if ($exit -ne 0 -or $bad.Count -gt 0) {
  throw "Tinydroid smoke test found problems. Inspect $log and $shot before sending anything to the phone."
}

Write-Host 'Smoke test passed. Next: run the release build and send it to the itel S25 for owner confirmation.'
