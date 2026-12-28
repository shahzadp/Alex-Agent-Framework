# UTF-8 Encoding Safety

## The bug this prevents

Windows PowerShell 5.1 reads extensionless/UTF-8-without-BOM text files using the
system ANSI code page (Windows-1252). A common sequence:

```powershell
$lines = Get-Content $path
[IO.File]::WriteAllLines($path, $lines, [Text.UTF8Encoding]::new($false))
```

turns `—` (UTF-8 `E2 80 94`) into `â€”`, then re-encodes that as UTF-8
(`C3 A2 E2 82 AC C2 9D`). Every pass adds another layer; three passes produce
`ÃƒÂ¢Ã¢â€šÂ¬Ã¢â‚¬Â`. All non-ASCII text in the file becomes gibberish - em dashes,
ellipses, symbols, emoji, Urdu/Arabic text, accented labels.

## Safe editing rules

1. Prefer the dedicated `edit` tool for targeted changes; it preserves encoding.
2. In PowerShell, always read/write explicitly as UTF-8:

```powershell
$path = '...\index.html'
$text = [IO.File]::ReadAllText($path, [Text.UTF8Encoding]::new($false, $true))
$text = $text.Replace('old', 'new')
[IO.File]::WriteAllText($path, $text, [Text.UTF8Encoding]::new($false))
```

3. In PowerShell 7+, `Get-Content -Encoding UTF8` / `Set-Content -Encoding utf8NoBOM`
   are safe. Never mix a default-encoding read with a UTF-8 write (or vice versa).
4. Keep `.ps1` files ASCII-only: PowerShell 5.1 parses script source as ANSI.
5. Do not use `(Get-Content $p) -replace ... | Set-Content $p` on UTF-8 files.

## Verify

```powershell
powershell -NoProfile -File D:\GitHub-Projects\Alex-Agent-Framework\scripts\verify-utf8.ps1 -Path .
```

Scans `.html`, `.js`, `.css`, `.json`, `.kt`, `.java`, `.md` for common mojibake
markers (`Ã`, `â€`, `Â`, `ðŸ`, U+FFFD).

## Repair (undo N layers)

Each layer is reversed by encoding the current text as Windows-1252 and decoding
those bytes as UTF-8, repeating until the mojibake count stops falling:

```powershell
$cp = [Text.Encoding]::GetEncoding(1252)
$u8 = [Text.UTF8Encoding]::new($false, $true)
for ($i = 0; $i -lt 6; $i++) {
  $next = $u8.GetString($cp.GetBytes($t))
  if (([regex]::Matches($next, '\u00C3|\u00C2|\u00E2')).Count -ge ([regex]::Matches($t, '\u00C3|\u00C2|\u00E2')).Count) { break }
  $t = $next
}
[IO.File]::WriteAllText($path, $t, [Text.UTF8Encoding]::new($false))
```

Always re-verify with `verify-utf8.ps1` and check the git diff for unexpected
changes before rebuilding.
