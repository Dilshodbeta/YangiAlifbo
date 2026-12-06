# Uch klaviaturani ro'yxatdan o'tkazish (administrator) — YangiAlifbo Setup
#   ly: «Oʻzbek — Yangi alifbo»     — Uzbek (lotin) ichida, lotin tugmalar : choy → çoy
#   lk: «Lotindan kirillga»          — Uzbek (lotin) ichida, lotin tugmalar : choy → чой
#   ky: «Kirilldan yangi alifboga»   — Uzbek (kirill) ichida, kirill tugmalar: чой → çoy
$ErrorActionPreference = 'Stop'
$base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts'
$kyFile = if (Test-Path "$env:WINDIR\System32\KBDUZB.DLL") { 'KBDUZB.DLL' } else { 'KBDRU.DLL' }
$layouts = @(
    @{ Key='ly'; Lang='0443'; Name='Oʻzbek — Yangi alifbo';    Old=@();                         File='KBDUS.DLL' },
    @{ Key='lk'; Lang='0443'; Name='Lotindan kirillga';         Old=@('Lotin → Kirill');         File='KBDUS.DLL' },
    @{ Key='ky'; Lang='0843'; Name='Kirilldan yangi alifboga';  Old=@('Kirill → Yangi alifbo');  File=$kyFile }
)
$removed = @()
$result = @{}
foreach ($L in $layouts) {
    $names = @($L.Name) + $L.Old
    $found = $null
    foreach ($k in (Get-ChildItem $base)) {
        $t = (Get-ItemProperty $k.PSPath).'Layout Text'
        if ($names -contains $t) {
            if ($k.PSChildName.Substring(4) -ieq $L.Lang -and -not $found) { $found = $k }
            else { $removed += $k.PSChildName.ToUpper(); Remove-Item $k.PSPath -Recurse }   # eski / noto'g'ri til
        }
    }
    if ($found) {
        $klid = $found.PSChildName
        $path = $found.PSPath
    } else {
        $ids = foreach ($k in (Get-ChildItem $base)) { $v = (Get-ItemProperty $k.PSPath).'Layout Id'; if ($v) { [Convert]::ToInt32($v, 16) } }
        $lid = '{0:x4}' -f ([int](($ids | Measure-Object -Maximum).Maximum) + 1)
        $n = 0xa
        do { $klid = ('{0:x}000' -f $n) + $L.Lang; $n++ } while (Test-Path (Join-Path $base $klid))
        $path = (New-Item -Path $base -Name $klid).PSPath
        New-ItemProperty -Path $path -Name 'Layout Id' -Value $lid | Out-Null
    }
    Set-ItemProperty -Path $path -Name 'Layout File' -Value $L.File
    Set-ItemProperty -Path $path -Name 'Layout Text' -Value $L.Name
    Set-ItemProperty -Path $path -Name 'Layout Display Name' -Value $L.Name
    $result[$L.Key] = "$($L.Lang):$($klid.ToUpper())"
}
Set-Content -Path (Join-Path $args[0] 'klid.txt') -Value ($result.Values | ForEach-Object { $_ }) -Encoding ASCII

# Foydalanuvchining til ro'yxati
$l = Get-WinUserLanguageList
foreach ($x in @($l)) { foreach ($r in $removed) { [void]$x.InputMethodTips.Remove("0443:$r"); [void]$x.InputMethodTips.Remove("0843:$r") } }
function Lang($pattern, $tag) {
    $x = $l | Where-Object { $_.LanguageTag -like $pattern } | Select-Object -First 1
    if (-not $x) { $l.Add($tag); $x = $l | Where-Object { $_.LanguageTag -like $pattern } | Select-Object -First 1 }
    return $x
}
$lat = $l | Where-Object { $_.LanguageTag -like 'uz*' -and $_.LanguageTag -notlike '*Cyrl*' } | Select-Object -First 1
if (-not $lat) { $l.Add('uz-Latn-UZ'); $lat = $l | Where-Object { $_.LanguageTag -like 'uz*' -and $_.LanguageTag -notlike '*Cyrl*' } | Select-Object -First 1 }
$lat.InputMethodTips.Clear()
$lat.InputMethodTips.Add($result['ly'])
$lat.InputMethodTips.Add($result['lk'])
$cyr = Lang 'uz-Cyrl*' 'uz-Cyrl-UZ'
$cyr.InputMethodTips.Clear()
$cyr.InputMethodTips.Add($result['ky'])
# bo'sh qolgan tillarni olib tashlash
foreach ($x in @($l)) { if ($x.InputMethodTips.Count -eq 0) { [void]$l.Remove($x) } }
Set-WinUserLanguageList $l -Force
Write-Output ("OK " + ($result.Values -join ' '))
