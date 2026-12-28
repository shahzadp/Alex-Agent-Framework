param(
  [Parameter(Mandatory = $true)][string]$Tag,
  [string]$Title,
  [string]$NotesFile,
  [string]$ApkPath = 'app\build\outputs\apk\release\app-release.apk',
  [switch]$ConfirmTested
)

$ErrorActionPreference = 'Stop'

if (-not $ConfirmTested) {
  throw 'Refusing to publish: pass -ConfirmTested only after the owner has confirmed the APK on the itel S25.'
}
if (-not (Test-Path $ApkPath)) {
  throw "APK not found: $ApkPath"
}
if ($NotesFile -and -not (Test-Path $NotesFile)) {
  throw "Notes file not found: $NotesFile"
}

$status = git status --porcelain
if ($status) {
  throw 'Working tree is not clean. Commit or stash changes before publishing.'
}

$branch = git branch --show-current
Write-Host ("Publishing {0} from branch {1}" -f $Tag, $branch)

git push origin $branch
if ($LASTEXITCODE -ne 0) { throw 'git push failed' }

$existingTag = git tag --list $Tag
if (-not $existingTag) {
  git tag $Tag
  git push origin $Tag
  if ($LASTEXITCODE -ne 0) { throw 'git push tag failed' }
}

$asset = (Resolve-Path $ApkPath).Path
$existingRelease = gh release view $Tag --json isDraft 2>$null
if ($LASTEXITCODE -eq 0) {
  gh release upload $Tag $asset --clobber
} else {
  $argsList = @('release', 'create', $Tag, $asset)
  if ($Title) { $argsList += @('--title', $Title) }
  if ($NotesFile) { $argsList += @('--notes-file', $NotesFile) }
  & gh @argsList
}
if ($LASTEXITCODE -ne 0) { throw 'gh release create/upload failed' }

Write-Host 'Verifying release:'
& gh release view $Tag --json tagName,name,isDraft,url,assets
