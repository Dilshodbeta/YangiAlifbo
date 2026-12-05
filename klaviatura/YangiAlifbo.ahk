#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ============================================================
;  YangiAlifbo Klaviatura — muallif: Juraqulov Dilshod
;  Odatdagidek yozing, harflar o'zi yangi alifboga o'tadi:
;      ch -> ç    sh -> ş    o' -> ö    g' -> ğ
;  Windows pastidagi til tugmasi bilan ishlaydi:
;      UZB tanlangan  -> yangi alifbo
;      ENG / RUS      -> oddiy yozish
;  Ctrl+Alt+L — hozirgi tilni "yangi alifbo tili" qilib belgilash
;  Ctrl+Alt+Y — butunlay yoqish / o'chirish
; ============================================================

APPNAME := "YangiAlifbo"
LNK     := A_Startup "\YangiAlifbo.lnk"
INI     := A_AppData "\YangiAlifbo.ini"
UZ_LATN := 0x0443                       ; O'zbek (lotin)
LAYOUT_NAME := "Oʻzbek — Yangi alifbo"  ; til ro'yxatida ko'rinadigan nom
KL_ROOT := "HKLM\SYSTEM\CurrentControlSet\Control\Keyboard Layouts"
INSTALLED := FileExist(A_ScriptDir "\installed.txt") != ""   ; Setup qo'yadigan belgi

; PowerShell yordamchisi: foydalanuvchining O'zbek (lotin) tili
PS_UZ := "
(
$l = Get-WinUserLanguageList
function UzLang { $l | Where-Object { $_.LanguageTag -like 'uz*' -and $_.LanguageTag -notlike '*Cyrl*' } | Select-Object -First 1 }
)"

; sozlamalar: TRIGGER = 0 -> har doim, aks holda shu til tanlanganda
TRIGGER := Integer(IniRead(INI, "main", "trigger", HasLang(UZ_LATN) ? UZ_LATN : 0))

M_ON    := "Yoqilgan   (Ctrl+Alt+Y)"
M_LANG  := "Faqat tanlangan tilda"
M_SET   := "Hozirgi tilni belgilash   (Ctrl+Alt+L)"
M_START := "Windows bilan birga ishga tushirish"
M_ADD   := "Til ro'yxatiga qo'shish: «" LAYOUT_NAME "»"
M_DEL   := "Til ro'yxatidan olib tashlash"

; ' va ` odatda "so'z oxiri" belgilari — ularni chiqarib tashlaymiz,
; aks holda o' / g' birikmalari tanilmaydi
#Hotstring EndChars -()[]{}:;"/\,.?!`n`s`t

; Quyidagi almashtirishlar faqat Active() rost bo'lganda ishlaydi
HotIf((*) => Active())
; Opsiyalar:  * darhol,  ? so'z ichida,  C katta/kichik farqlanadi,  T matn
for p in [["ch","ç"],["Ch","Ç"],["CH","Ç"],["cH","ç"]
        , ["sh","ş"],["Sh","Ş"],["SH","Ş"],["sH","ş"]]
    Hotstring(":*?CT:" p[1], p[2])
; tutuq belgisining klaviaturadan yoziladigan barcha ko'rinishlari
for a in ["'", "``", "‘", "’", "ʻ", "ʼ"] {
    Hotstring(":*?CT:o" a, "ö")
    Hotstring(":*?CT:O" a, "Ö")
    Hotstring(":*?CT:g" a, "ğ")
    Hotstring(":*?CT:G" a, "Ğ")
}
HotIf()

; ---------- tray menyusi ----------
A_TrayMenu.Delete()
A_TrayMenu.Add(M_ON, (*) => Toggle())
A_TrayMenu.Add(M_LANG, (*) => ToggleLangMode())
A_TrayMenu.Add(M_SET, (*) => SetTriggerLang())
; O'rnatuvchi (Setup) bilan o'rnatilgan bo'lsa, avtomatik ishga tushirish va
; til ro'yxatini o'rnatuvchi boshqaradi — bu bandlar faqat ko'chma nusxada
if !INSTALLED {
    A_TrayMenu.Add(M_START, (*) => ToggleStartup())
    A_TrayMenu.Add()
    A_TrayMenu.Add(M_ADD, (*) => InstallLayout())
    A_TrayMenu.Add(M_DEL, (*) => RemoveLayout())
}
A_TrayMenu.Add()
A_TrayMenu.Add("Qoidalar", (*) => ShowRules())
A_TrayMenu.Add("Chiqish", (*) => ExitApp())
A_TrayMenu.Default := M_ON
UpdateMenu()
TrayTip(TRIGGER
    ? "Pastdagi til tugmasida " LangName(TRIGGER) " tanlanganda ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi."
    : "Odatdagidek yozing: ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi.`nO'chirish: Ctrl+Alt+Y", APPNAME " ishga tushdi")

; Birinchi ishga tushishda til ro'yxatiga qo'shishni taklif qilamiz
if !INSTALLED && !LayoutKLID() && IniRead(INI, "main", "asked", "") = "" {
    IniWrite(1, INI, "main", "asked")
    if MsgBox("Windows pastidagi til ro'yxatiga (ENG, RUS yoniga)`n«" LAYOUT_NAME "» qo'shilsinmi?`n`n"
        . "U tanlanganda ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi.`n"
        . "Administrator ruxsati so'raladi.", APPNAME, "YesNo Iconi") = "Yes"
        InstallLayout()
}

#SuspendExempt
^!y::Toggle()
^!l::SetTriggerLang()
#SuspendExempt False

; ---------- yordamchi funksiyalar ----------

; Faol oynadagi klaviatura tili (LANGID), masalan 0x0443 = O'zbek lotin
CurLang() {
    hwnd := WinExist("A")
    if !hwnd
        return 0
    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    return DllCall("GetKeyboardLayout", "UInt", tid, "Ptr") & 0xFFFF
}

Active() {
    global TRIGGER
    return !TRIGGER || CurLang() = TRIGGER
}

; Shu til Windows'ga qo'shilganmi
HasLang(id) {
    n := DllCall("GetKeyboardLayoutList", "Int", 0, "Ptr", 0)
    if n <= 0
        return false
    buf := Buffer(n * A_PtrSize)
    DllCall("GetKeyboardLayoutList", "Int", n, "Ptr", buf)
    loop n
        if (NumGet(buf, (A_Index - 1) * A_PtrSize, "Ptr") & 0xFFFF) = id
            return true
    return false
}

; Tugmadagi qisqa nom: UZB, ENG, RUS ...
LangName(id) {
    buf := Buffer(64, 0)
    if DllCall("GetLocaleInfoW", "UInt", id, "UInt", 0x3, "Ptr", buf, "Int", 32)
        return StrGet(buf)
    return Format("0x{:04X}", id)
}

SetTriggerLang() {
    global TRIGGER
    id := CurLang()
    if !id
        return
    TRIGGER := id
    IniWrite(TRIGGER, INI, "main", "trigger")
    UpdateMenu()
    Tip("Yangi alifbo tili: " LangName(id) "`nShu til tanlanganda ç ş ö ğ ishlaydi")
}

ToggleLangMode() {
    global TRIGGER
    if TRIGGER
        TRIGGER := 0
    else {
        TRIGGER := HasLang(UZ_LATN) ? UZ_LATN : CurLang()
        if !TRIGGER {
            MsgBox("Avval kerakli klaviatura tilini tanlang, so'ng Ctrl+Alt+L bosing.", APPNAME)
            return
        }
    }
    IniWrite(TRIGGER, INI, "main", "trigger")
    UpdateMenu()
    Tip(TRIGGER ? "Faqat " LangName(TRIGGER) " tanlanganda ishlaydi" : "Har doim ishlaydi (har qanday tilda)")
}

Toggle() {
    Suspend(-1)
    UpdateMenu()
    Tip(A_IsSuspended ? "YangiAlifbo: O'CHIQ — oddiy yozish" : "YangiAlifbo: YOQILGAN — ç ş ö ğ")
}

; ---------- til ro'yxatiga qo'shish ----------
; Windows'ning standart US klaviaturasi (KBDUS.DLL) «Oʻzbek — Yangi alifbo»
; nomi bilan ro'yxatdan o'tkaziladi va O'zbek (lotin) tiliga qo'shiladi.
; Shu klaviatura tanlanganda dastur harflarni o'giradi.

; Ro'yxatdan o'tgan bo'lsa, uning kodini (masalan A0000443) qaytaradi
LayoutKLID() {
    try {
        Loop Reg KL_ROOT, "K"
            if RegRead(KL_ROOT "\" A_LoopRegName, "Layout Text", "") = LAYOUT_NAME
                return StrUpper(A_LoopRegName)
    }
    return ""
}

RunPS(code, admin := false) {
    f := A_Temp "\YangiAlifbo_" A_TickCount ".ps1"
    FileAppend("$ErrorActionPreference = 'Stop'`r`n" code, f, "UTF-8")
    try {
        RunWait((admin ? "*RunAs " : "") 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' f '"', , "Hide")
        ok := true
    } catch
        ok := false
    try FileDelete(f)
    return ok
}

InstallLayout() {
    global TRIGGER
    klid := LayoutKLID()
    if !klid {
        ok := RunPS("
        (
        $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts'
        $keys = Get-ChildItem $base
        $ids = foreach ($k in $keys) { $v = (Get-ItemProperty $k.PSPath).'Layout Id'; if ($v) { [Convert]::ToInt32($v, 16) } }
        $lid = '{0:x4}' -f ([int](($ids | Measure-Object -Maximum).Maximum) + 1)
        $n = 0xa
        do { $klid = ('{0:x}' -f $n) + '0000443'; $n++ } while (Test-Path (Join-Path $base $klid))
        $p = New-Item -Path $base -Name $klid
        New-ItemProperty -Path $p.PSPath -Name 'Layout File' -Value 'KBDUS.DLL' | Out-Null
        New-ItemProperty -Path $p.PSPath -Name 'Layout Id' -Value $lid | Out-Null
        )" "`r`nNew-ItemProperty -Path $p.PSPath -Name 'Layout Text' -Value '" LAYOUT_NAME "' | Out-Null", true)
        klid := LayoutKLID()
        if !ok || !klid {
            MsgBox("Qo'shib bo'lmadi: administrator ruxsati berilmadi yoki xato yuz berdi.", APPNAME, "Icon!")
            return
        }
    }
    ; foydalanuvchining til ro'yxati: O'zbek (lotin) ichida faqat bizning klaviatura
    RunPS(PS_UZ "
    (
    `r`n$uz = UzLang
    if (-not $uz) { $l.Add('uz-Latn-UZ'); $uz = UzLang }
    $uz.InputMethodTips.Clear()
    )" "`r`n$uz.InputMethodTips.Add('0443:" klid "')`r`nSet-WinUserLanguageList $l -Force")
    TRIGGER := UZ_LATN
    IniWrite(TRIGGER, INI, "main", "trigger")
    UpdateMenu()
    MsgBox("Tayyor! Pastdagi til tugmasini bosing (yoki Win+Probel):`n"
        . "«" LAYOUT_NAME "» (UZB) paydo bo'ldi.`n`n"
        . "Uni tanlasangiz — yangi alifbo, ENG / RUS — oddiy yozish.`n"
        . "Ro'yxatda ko'rinmasa, tizimdan chiqib qayta kiring.", APPNAME, "Iconi")
}

RemoveLayout() {
    klid := LayoutKLID()
    if !klid {
        MsgBox("«" LAYOUT_NAME "» til ro'yxatida yo'q.", APPNAME)
        return
    }
    if MsgBox("«" LAYOUT_NAME "» til ro'yxatidan olib tashlansinmi?", APPNAME, "YesNo Icon?") != "Yes"
        return
    RunPS(PS_UZ "
    (
    `r`n$uz = UzLang
    if ($uz) {
    )" "`r`n  [void]$uz.InputMethodTips.Remove('0443:" klid "')`r`n"
    . "  if ($uz.InputMethodTips.Count -eq 0) { [void]$l.Remove($uz) }`r`n  Set-WinUserLanguageList $l -Force`r`n}")
    RunPS("Remove-Item -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Keyboard Layouts\" klid "' -Recurse", true)
    UpdateMenu()
    MsgBox("Olib tashlandi.", APPNAME)
}

ToggleStartup() {
    if FileExist(LNK)
        FileDelete(LNK)
    else if A_IsCompiled
        FileCreateShortcut(A_ScriptFullPath, LNK, A_ScriptDir)
    else
        FileCreateShortcut(A_AhkPath, LNK, A_ScriptDir, '"' A_ScriptFullPath '"')
    UpdateMenu()
}

Tip(msg) {
    ToolTip(msg)
    SetTimer(() => ToolTip(), -1600)
}

UpdateMenu() {
    global TRIGGER
    if A_IsSuspended
        A_TrayMenu.Uncheck(M_ON)
    else
        A_TrayMenu.Check(M_ON)
    if !INSTALLED {
        if FileExist(LNK)
            A_TrayMenu.Check(M_START)
        else
            A_TrayMenu.Uncheck(M_START)
    }
    if TRIGGER
        A_TrayMenu.Check(M_LANG)
    else
        A_TrayMenu.Uncheck(M_LANG)
    A_IconTip := APPNAME (A_IsSuspended ? " — o'chiq"
        : TRIGGER ? " — " LangName(TRIGGER) " tanlanganda ishlaydi"
        : " — har doim yoqilgan")
}

ShowRules() {
    MsgBox("
    (
    Odatdagidek yozing — harflar o'zi almashadi:

        ch  →  ç          Ch, CH  →  Ç
        sh  →  ş          Sh, SH  →  Ş
        o'  →  ö          O'      →  Ö
        g'  →  ğ          G'      →  Ğ

    Tutuq belgisi sifatida  '  ``  ‘  ’  ʻ  ʼ  hammasi taniladi.
    ma'no, a'zo kabi so'zlar o'zgarmaydi.

    Til tugmasi (Windows pastida, soat yonida):
      • UZB tanlansa — yangi alifbo, ENG / RUS — oddiy yozish.
      • Win+Probel yoki Alt+Shift bilan tilni almashtiring.
      • Boshqa tilni belgilash: o'sha tilni tanlab Ctrl+Alt+L.
      • Menyuda "Faqat tanlangan tilda" belgisini olib tashlasangiz,
        har qanday tilda ishlaydi.

    Ctrl+Alt+Y — butunlay yoqish / o'chirish.
    )", APPNAME " — qoidalar")
}
