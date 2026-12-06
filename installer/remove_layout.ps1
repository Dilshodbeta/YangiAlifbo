# Klaviaturalarni olib tashlash — YangiAlifbo Setup
$ErrorActionPreference = 'Continue'
$f = Join-Path $args[0] 'klid.txt'
if (-not (Test-Path $f)) { exit 0 }
$klids = Get-Content $f | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() }
$l = Get-WinUserLanguageList
foreach ($x in @($l)) {
    foreach ($k in $klids) { [void]$x.InputMethodTips.Remove("0443:$k") }
    if ($x.InputMethodTips.Count -eq 0) { [void]$l.Remove($x) }
}
Set-WinUserLanguageList $l -Force
foreach ($k in $klids) { Remove-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\$k" -Recurse -ErrorAction SilentlyContinue }
