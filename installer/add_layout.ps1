# Klaviaturani ro'yxatdan o'tkazish (administrator) — YangiAlifbo Setup
$ErrorActionPreference = 'Stop'
$name = 'Oʻzbek — Yangi alifbo'
$base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts'
$keys = Get-ChildItem $base
$mine = $keys | Where-Object { (Get-ItemProperty $_.PSPath).'Layout Text' -eq $name } | Select-Object -First 1
if ($mine) {
    $klid = $mine.PSChildName
} else {
    $ids = foreach ($k in $keys) { $v = (Get-ItemProperty $k.PSPath).'Layout Id'; if ($v) { [Convert]::ToInt32($v, 16) } }
    $lid = '{0:x4}' -f ([int](($ids | Measure-Object -Maximum).Maximum) + 1)
    $n = 0xa
    do { $klid = ('{0:x}' -f $n) + '0000443'; $n++ } while (Test-Path (Join-Path $base $klid))
    $p = New-Item -Path $base -Name $klid
    New-ItemProperty -Path $p.PSPath -Name 'Layout File' -Value 'KBDUS.DLL' | Out-Null
    New-ItemProperty -Path $p.PSPath -Name 'Layout Id'   -Value $lid | Out-Null
    New-ItemProperty -Path $p.PSPath -Name 'Layout Text' -Value $name | Out-Null
}
$klid = $klid.ToUpper()
Set-Content -Path (Join-Path $args[0] 'klid.txt') -Value $klid -Encoding ASCII

# Foydalanuvchining til ro'yxati: O'zbek (lotin) ichida faqat shu klaviatura
$l = Get-WinUserLanguageList
function UzLang { $l | Where-Object { $_.LanguageTag -like 'uz*' -and $_.LanguageTag -notlike '*Cyrl*' } | Select-Object -First 1 }
$uz = UzLang
if (-not $uz) { $l.Add('uz-Latn-UZ'); $uz = UzLang }
$uz.InputMethodTips.Clear()
$uz.InputMethodTips.Add("0443:$klid")
Set-WinUserLanguageList $l -Force
Write-Output "OK $klid"
