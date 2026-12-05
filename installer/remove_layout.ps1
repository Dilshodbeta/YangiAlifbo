# Klaviaturani olib tashlash — YangiAlifbo Setup
$ErrorActionPreference = 'Continue'
$f = Join-Path $args[0] 'klid.txt'
if (-not (Test-Path $f)) { exit 0 }
$klid = (Get-Content $f -Raw).Trim()
$l = Get-WinUserLanguageList
foreach ($x in @($l)) {
    if ($x.InputMethodTips -contains "0443:$klid") {
        [void]$x.InputMethodTips.Remove("0443:$klid")
        if ($x.InputMethodTips.Count -eq 0) { [void]$l.Remove($x) }
    }
}
Set-WinUserLanguageList $l -Force
Remove-Item -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\$klid" -Recurse -ErrorAction SilentlyContinue
