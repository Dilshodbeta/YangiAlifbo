# Klaviaturalarni olib tashlash — YangiAlifbo Setup
$ErrorActionPreference = 'Continue'
$f = Join-Path $args[0] 'klid.txt'
if (-not (Test-Path $f)) { exit 0 }
$tips = Get-Content $f | ForEach-Object { $_.Trim() } | Where-Object { $_ }
$l = Get-WinUserLanguageList
foreach ($x in @($l)) {
    foreach ($t in $tips) { [void]$x.InputMethodTips.Remove($t) }
    if ($x.InputMethodTips.Count -eq 0) { [void]$l.Remove($x) }
}
Set-WinUserLanguageList $l -Force
foreach ($t in $tips) {
    $klid = ($t -split ':')[-1]
    Remove-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\$klid" -Recurse -ErrorAction SilentlyContinue
}
