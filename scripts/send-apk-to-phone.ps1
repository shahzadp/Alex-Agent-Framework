param(
  [string]$ApkPath = 'app\build\outputs\apk\release\app-release.apk',
  [string]$DeviceId = '3c554be583dc4c8cab3e1acefb2887b6'
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path $ApkPath)) {
  throw "APK not found: $ApkPath (run the release build first)"
}

$cli = Get-Command kdeconnect-cli -ErrorAction SilentlyContinue
if (-not $cli) {
  throw 'kdeconnect-cli not found on PATH'
}

$full = (Resolve-Path $ApkPath).Path
$item = Get-Item $full
Write-Host ("Sending {0} ({1} bytes) to itel S25 [{2}]" -f $full, $item.Length, $DeviceId)

& $cli.Source -d $DeviceId --share $full
if ($LASTEXITCODE -ne 0) {
  throw "kdeconnect-cli --share failed with exit code $LASTEXITCODE"
}

Write-Host 'Sent. Wait for the owner to confirm the build before publishing.'
