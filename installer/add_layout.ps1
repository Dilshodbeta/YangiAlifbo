# Uch klaviaturani ro'yxatdan o'tkazish (administrator) — YangiAlifbo Setup
# 1) Oʻzbek — Yangi alifbo  (lotin tugmalar, KBDUS)  : choy → çoy
# 2) Kirill → Yangi alifbo  (kirill tugmalar, KBDUZB): чой → çoy
# 3) Lotin → Kirill         (lotin tugmalar, KBDUS)  : choy → чой
$ErrorActionPreference = 'Stop'
$base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts'
$layouts = @(
    @{ Key = 'ly'; Name = 'Oʻzbek — Yangi alifbo'; File = 'KBDUS.DLL' },
    @{ Key = 'ky'; Name = 'Kirill → Yangi alifbo'; File = 'KBDUZB.DLL' },
    @{ Key = 'lk'; Name = 'Lotin → Kirill';        File = 'KBDUS.DLL' }
)
if (-not (Test-Path "$env:WINDIR\System32\KBDUZB.DLL")) { $layouts[1].File = 'KBDRU.DLL' }

$out = @()
foreach ($L in $layouts) {
    $keys = Get-ChildItem $base
    $mine = $keys | Where-Object { (Get-ItemProperty $_.PSPath).'Layout Text' -eq $L.Name } | Select-Object -First 1
    if ($mine) {
        $klid = $mine.PSChildName
        Set-ItemProperty -Path $mine.PSPath -Name 'Layout File' -Value $L.File
    } else {
        $ids = foreach ($k in $keys) { $v = (Get-ItemProperty $k.PSPath).'Layout Id'; if ($v) { [Convert]::ToInt32($v, 16) } }
        $lid = '{0:x4}' -f ([int](($ids | Measure-Object -Maximum).Maximum) + 1)
        $n = 0xa
        do { $klid = ('{0:x}' -f $n) + '0000443'; $n++ } while (Test-Path (Join-Path $base $klid))
        $p = New-Item -Path $base -Name $klid
        New-ItemProperty -Path $p.PSPath -Name 'Layout File' -Value $L.File | Out-Null
        New-ItemProperty -Path $p.PSPath -Name 'Layout Id'   -Value $lid | Out-Null
        New-ItemProperty -Path $p.PSPath -Name 'Layout Text' -Value $L.Name | Out-Null
    }
    $out += $klid.ToUpper()
}
Set-Content -Path (Join-Path $args[0] 'klid.txt') -Value $out -Encoding ASCII

# Foydalanuvchining til ro'yxati: O'zbek (lotin) ichida uchala klaviatura
$l = Get-WinUserLanguageList
function UzLang { $l | Where-Object { $_.LanguageTag -like 'uz*' -and $_.LanguageTag -notlike '*Cyrl*' } | Select-Object -First 1 }
$uz = UzLang
if (-not $uz) { $l.Add('uz-Latn-UZ'); $uz = UzLang }
$uz.InputMethodTips.Clear()
foreach ($k in $out) { $uz.InputMethodTips.Add("0443:$k") }
Set-WinUserLanguageList $l -Force
Write-Output ("OK " + ($out -join ' '))
