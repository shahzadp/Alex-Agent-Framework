param(
  [string]$Path = '.',
  # Markdown is excluded by default because docs may quote mojibake examples on purpose.
  [string[]]$Extensions = @('.html', '.js', '.css', '.json', '.kt', '.java', '.xml', '.kts')
)

$ErrorActionPreference = 'Stop'
$pattern = '\u00C3|\u00C2|\u00E2\u20AC|\u00F0\u0178|\uFFFD'
$utf8 = [Text.UTF8Encoding]::new($false, $true)
$files = Get-ChildItem -Path $Path -Recurse -File |
  Where-Object { $Extensions -contains $_.Extension -and $_.FullName -notmatch '[\\/](node_modules|\.git|build|out|dist)[\\/]' }

$hits = 0
foreach ($f in $files) {
  try {
    $t = [IO.File]::ReadAllText($f.FullName, $utf8)
  } catch {
    Write-Host ("INVALID UTF-8: {0}" -f $f.FullName)
    $hits++
    continue
  }
  $n = ([regex]::Matches($t, $pattern)).Count
  if ($n -gt 0) {
    Write-Host ("MOJIBAKE ({0}): {1}" -f $n, $f.FullName)
    $hits++
  }
}

Write-Host ("Scanned {0} files, {1} with encoding issues." -f $files.Count, $hits)
if ($hits -gt 0) { exit 1 }
