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
;  Kirill → Yangi: o'zbek kirill (yoki RUS) klaviaturada yozilgani
;      шаҳар → şahar, чой → çoy, ўғил → öğil
;  Lotin → Kirill (Ctrl+Alt+K): shahar → шаҳар, o'g'il → ўғил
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
; yo'nalish: "yangi" (natija — yangi alifbo) yoki "kirill" (lotinda yozilgani kirillda)
TARGET  := IniRead(INI, "main", "target", "yangi")
KIR_IN  := Integer(IniRead(INI, "main", "kir_in", 1))   ; kirill klaviaturadagini yangi alifboga
KIR_RU  := Integer(IniRead(INI, "main", "kir_ru", 0))   ; RUS klaviaturada ham
UZ_CYRL := 0x0843                                        ; O'zbek (kirill)
RU      := 0x0419
; Setup til ro'yxatiga qo'shadigan uchta klaviatura: nom → rejim
LAYOUT_MODES := Map("Oʻzbek — Yangi alifbo", "ly", "Kirilldan yangi alifboga", "ky", "Lotindan kirillga", "lk"
    , "Kirill → Yangi alifbo", "ky", "Lotin → Kirill", "lk")   ; oxirgi ikkitasi — 1.3 dagi eski nomlar
HI_MODE := LayoutHiMap()   ; HKL yuqori so'zi (0xF000 + Layout Id) → "ly" / "ky" / "lk"
LAYOUTS_READY := HI_MODE.Count > 0   ; til ro'yxatidagi klaviaturalar rejimni belgilaydi

M_ON    := "Yoqilgan   (Ctrl+Alt+Y)"
M_LANG  := "Faqat tanlangan tilda"
M_SET   := "Hozirgi tilni belgilash   (Ctrl+Alt+L)"
M_START := "Windows bilan birga ishga tushirish"
M_ADD   := "Til ro'yxatiga qo'shish: «" LAYOUT_NAME "»"
M_DEL   := "Til ro'yxatidan olib tashlash"
M_TNEW  := "Natija: yangi alifbo (ç ş ö ğ)"
M_TKIR  := "Natija: kirill (ш ч ў ғ)   (Ctrl+Alt+K)"
M_KIRIN := "Kirill klaviaturada yozilganini yangi alifboga"
M_KIRRU := "… RUS klaviaturada ham"
M_ADDCY := "O'zbek kirill klaviaturasini qo'shish"

; ' va ` odatda "so'z oxiri" belgilari — ularni chiqarib tashlaymiz,
; aks holda o' / g' birikmalari tanilmaydi
#Hotstring EndChars -()[]{}:;"/\,.?!`n`s`t

; ---------- 1) eski lotin → yangi alifbo ----------
; Opsiyalar:  * darhol,  ? so'z ichida,  C katta/kichik farqlanadi,  T matn
HotIf((*) => ModeIs("ly"))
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

; ---------- 2) kirill → yangi  va  3) lotin → kirill ----------
; Bu ikki rejimda har bir harf o'giriladi va natija oldingi harfga bog'liq
; (ц → s/ts, е → ye/e, s+h → ш, y+a → я). Shuning uchun hotstring emas,
; o'z hisobimiz: ekrandagi oxirgi harf (LAST) eslab qolinadi va har bir bosilgan
; tugma brauzerdagi konvertor (alifbo/index.html) bilan bir xil qoidalar bo'yicha
; o'giriladi.
KY := Map("а","a","б","b","в","v","г","g","д","d","е","e","ё","yo","ж","j","з","z","и","i","й","y"
    , "к","k","л","l","м","m","н","n","о","o","п","p","р","r","с","s","т","t","у","u","ф","f","х","x"
    , "ц","ts","ч","ç","ш","ş","щ","şç","ъ","ʼ","ы","i","ь","","э","e","ю","yu","я","ya","ў","ö"
    , "қ","q","ғ","ğ","ҳ","h")
LK := Map("a","а","b","б","c","ц","d","д","e","е","f","ф","g","г","h","ҳ","i","и","j","ж","k","к"
    , "l","л","m","м","n","н","o","о","p","п","q","қ","r","р","s","с","t","т","u","у","v","в","w","в"
    , "x","х","y","й","z","з")
LKP := Map("с", Map("h","ш"), "ц", Map("h","ч"), "о", Map("'","ў"), "г", Map("'","ғ")
    , "й", Map("a","я","u","ю","o","ё","e","е"), "ё", Map("'","йў"))
LATV := "aeiouöAEIOUÖ"
APOS_ALL := "'``‘’ʻʼ"
LAST := ""          ; ekrandagi oxirgi harf (bizning hisobimizda)
LAST_WIN := 0

; V — harflar dasturga o'tadi; I1 — AutoHotkey o'zi yuborgan matnni hisobga olmaydi
TYPER := InputHook("V I1")
TYPER.OnChar := OnTypedChar
TYPER.KeyOpt("{Backspace}{Delete}{Left}{Right}{Up}{Down}{Home}{End}{PgUp}{PgDn}{Enter}{NumpadEnter}{Tab}{Esc}", "N")
TYPER.OnKeyDown := (*) => ResetLast()
TYPER.Start()
SetTimer(WatchFocus, 300)

; ---------- rejim ko'rsatkichi ----------
; Windows til tugmasida uchala rejim ham «UZB» bo'lib ko'rinadi, shuning uchun
; rejim almashganda ekran burchagida xabar chiqadi va tray belgisi o'zgaradi.
MODE_INFO := Map(
    "ly",  ["Oʻzbek — Yangi alifbo",    "choy, o'g'il  →  çoy, öğil", "4F46E5"],
    "lk",  ["Lotindan kirillga",         "choy, o'g'il  →  чой, ўғил", "0F766E"],
    "ky",  ["Kirilldan yangi alifboga",  "чой, ўғил  →  çoy, öğil",     "C2410C"],
    "",    ["Oddiy yozish",              "o'girish o'chiq (ENG / RUS)", "4B5563"])
CUR_MODE := "-"
OSD := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")   ; E0x20: sichqoncha o'tib ketadi
OSD.MarginX := 20, OSD.MarginY := 12
OSD.SetFont("s14 cFFFFFF bold", "Segoe UI")
OSD_T1 := OSD.AddText("w320", "")
OSD.SetFont("s11 cF3F4F6 norm", "Segoe UI")
OSD_T2 := OSD.AddText("w320 y+2", "")
SetTimer(WatchMode, 250)


; ---------- tray menyusi ----------
A_TrayMenu.Delete()
A_TrayMenu.Add(M_ON, (*) => Toggle())
A_TrayMenu.Add(M_LANG, (*) => ToggleLangMode())
A_TrayMenu.Add(M_SET, (*) => SetTriggerLang())
; rejim tanlash bandlari — faqat til ro'yxatida bizning klaviaturalar bo'lmasa
; (bo'lsa, rejim Win+Probel bilan tanlangan klaviaturadan aniqlanadi)
if !LAYOUTS_READY {
    A_TrayMenu.Add()
    A_TrayMenu.Add(M_TNEW, (*) => SetTarget("yangi"))
    A_TrayMenu.Add(M_TKIR, (*) => SetTarget("kirill"))
    A_TrayMenu.Add(M_KIRIN, (*) => ToggleIni("KIR_IN", "kir_in"))
    A_TrayMenu.Add(M_KIRRU, (*) => ToggleIni("KIR_RU", "kir_ru"))
    A_TrayMenu.Add(M_ADDCY, (*) => AddUzCyrl())
}
; O'rnatuvchi (Setup) bilan o'rnatilgan bo'lsa, avtomatik ishga tushirish va
; til ro'yxatini o'rnatuvchi boshqaradi — bu bandlar faqat ko'chma nusxada
if !INSTALLED {
    A_TrayMenu.Add(M_START, (*) => ToggleStartup())
    A_TrayMenu.Add()
    A_TrayMenu.Add(M_ADD, (*) => InstallLayout())
    A_TrayMenu.Add(M_DEL, (*) => RemoveLayout())
}
A_TrayMenu.Add()
A_TrayMenu.Add("Konvertorni ochish (Word, Excel, matn)", (*) => OpenConverter())
A_TrayMenu.Add("Holatni tekshirish", (*) => ShowStatus())
A_TrayMenu.Add("Qoidalar", (*) => ShowRules())
A_TrayMenu.Add("Chiqish", (*) => ExitApp())
A_TrayMenu.Default := M_ON
UpdateMenu()
TrayTip(LAYOUTS_READY
    ? "Win+Probel bilan tanlang:`n• Oʻzbek — Yangi alifbo (choy → çoy)`n• Lotindan kirillga (choy → чой)`n• Kirilldan yangi alifboga (чой → çoy)"
    : TRIGGER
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
^!k::(LAYOUTS_READY ? Tip("Rejimni Win+Probel bilan tanlang: «Lotindan kirillga»") : SetTarget(TARGET = "kirill" ? "yangi" : "kirill"))
^!o::OpenConverter()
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

; Rejim o'zgarsa: tray belgisi, maslahat matni va ekran burchagidagi xabar
WatchMode() {
    global CUR_MODE, MODE_INFO
    if !LAYOUTS_READY
        return
    m := A_IsSuspended ? "" : LayoutMode()
    if m = CUR_MODE
        return
    first := CUR_MODE = "-"
    CUR_MODE := m
    info := MODE_INFO[m]
    ico := A_ScriptDir "\icons\mode_" (m = "" ? "off" : m) ".ico"
    if FileExist(ico)
        TraySetIcon(ico, , true)   ; true: Suspend belgini o'zgartirmasin
    A_IconTip := APPNAME " — " info[1] "`n" info[2]
    if !first && LAYOUTS_READY
        ShowOSD(info)
}

ShowOSD(info) {
    global OSD, OSD_T1, OSD_T2
    OSD.BackColor := info[3]
    OSD_T1.Value := info[1]
    OSD_T2.Value := info[2]
    OSD.Show("NoActivate AutoSize Hide")
    OSD.GetPos(, , &w, &h)
    MonitorGetWorkArea(MonitorGetPrimary(), , , &r, &b)
    OSD.Show("NoActivate x" (r - w - 16) " y" (b - h - 16))
    try DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", OSD.Hwnd, "Int", 33, "Int*", 2, "Int", 4)  ; Win11: yumaloq burchak
    SetTimer(HideOSD, -1800)
}

HideOSD() {
    global OSD
    OSD.Hide()
}

; ---------- harfma-harf o'girish ----------
IsLet(x) => x != "" && RegExMatch(x, "^\p{L}$")
IsUp(x) => x !== StrLower(x)
CapFirst(r) => StrUpper(SubStr(r, 1, 1)) SubStr(r, 2)

ResetLast() {
    global LAST
    LAST := ""
}

WatchFocus() {
    global LAST_WIN
    w := WinExist("A")
    if w != LAST_WIN {
        LAST_WIN := w
        ResetLast()
    }
}

~LButton::ResetLast()
~RButton::ResetLast()
~MButton::ResetLast()

; kirill → yangi: е so'z boshida/unlidan keyin «ye», ц so'z boshida «s», ь tushadi
StepKY(prev, c) {
    global KY, LATV
    lo := StrLower(c)
    if !KY.Has(lo)
        return 0
    r := KY[lo]
    if lo == "е"
        r := (!IsLet(prev) || InStr(LATV, prev, true) || prev == "ʼ") ? "ye" : "e"
    if lo == "ц"
        r := IsLet(prev) ? "ts" : "s"
    if c !== lo && r != ""
        r := (IsLet(prev) && IsUp(prev)) ? StrUpper(r) : CapFirst(r)
    return {del: false, ins: r}
}

; lotin → kirill: s+h → ш, c+h → ч, o+' → ў, g+' → ғ, y+a/u/o/e → я/ю/ё/е, so'z boshida e → э
StepLK(prev, c) {
    global LK, LKP, APOS_ALL
    cl := StrLower(c)
    key := InStr(APOS_ALL, c, true) ? "'" : cl
    if prev != "" {
        pl := StrLower(prev)
        if LKP.Has(pl) && LKP[pl].Has(key) {
            r := LKP[pl][key]
            if IsUp(prev)
                r := IsUp(c) ? StrUpper(r) : CapFirst(r)
            return {del: true, ins: r}
        }
    }
    if key == "'"
        return IsLet(prev) ? {del: false, ins: "ъ"} : 0
    if !LK.Has(cl)
        return 0
    r := LK[cl]
    if cl == "e" && !IsLet(prev)
        r := "э"
    if c !== cl
        r := StrUpper(r)
    return {del: false, ins: r}
}

OnTypedChar(ih, ch) {
    global LAST
    if A_IsSuspended {
        LAST := ch
        return
    }
    r := ModeIs("lk") ? StepLK(LAST, ch) : ModeIs("ky") ? StepKY(LAST, ch) : 0
    if !IsObject(r) {
        LAST := ch
        return
    }
    ; yozilgan harfni (va juftlikda oldingi harfni ham) o'chirib, natijani yozamiz
    Send("{BS " (r.del ? 2 : 1) "}")
    if r.ins != "" {
        SendText(r.ins)
        LAST := SubStr(r.ins, -1)
    } else if r.del {
        LAST := ""
    }
}

; Til ro'yxatida tanlangan klaviatura bo'yicha rejim. Uchta klaviaturadan biri
; tanlangan bo'lsa — o'sha rejim; aks holda menyu sozlamalari (eski usul).
ModeIs(m) {
    global TARGET
    cur := LayoutMode()
    if cur != ""
        return cur = m
    if m = "ly"
        return Active() && TARGET = "yangi"
    if m = "lk"
        return Active() && TARGET = "kirill"
    return ActiveKY()
}

LayoutMode() {
    global HI_MODE
    if !HI_MODE.Count
        return ""
    hwnd := WinExist("A")
    if !hwnd
        return ""
    tid := DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt")
    hi := (DllCall("GetKeyboardLayout", "UInt", tid, "Ptr") >> 16) & 0xFFFF
    return HI_MODE.Has(hi) ? HI_MODE[hi] : ""
}

; Ro'yxatdan o'tgan klaviaturalar: Layout Text → Layout Id → HKL yuqori so'zi
LayoutHiMap() {
    global LAYOUT_MODES, KL_ROOT
    m := Map()
    try {
        Loop Reg KL_ROOT, "K" {
            k := KL_ROOT "\" A_LoopRegName
            t := RegRead(k, "Layout Text", "")
            if LAYOUT_MODES.Has(t) {
                id := RegRead(k, "Layout Id", "")
                if id != ""
                    m[0xF000 | Integer("0x" id)] := LAYOUT_MODES[t]
            }
        }
    }
    return m
}

; Kirill → yangi: o'zbek kirill (yoki ruxsat berilsa RUS) klaviaturasi tanlanganda
ActiveKY() {
    global
    if TARGET != "yangi" || !KIR_IN
        return false
    lang := CurLang()
    return lang = UZ_CYRL || (KIR_RU && lang = RU)
}

SetTarget(t) {
    global TARGET
    TARGET := t
    IniWrite(TARGET, INI, "main", "target")
    UpdateMenu()
    Tip(t = "kirill" ? "Lotinda yozing — natija kirillda: shahar → шаҳар" : "Natija — yangi alifbo: ch → ç, ш → ş")
}

ToggleIni(name, key) {
    global
    %name% := !%name%
    IniWrite(%name% ? 1 : 0, INI, "main", key)
    UpdateMenu()
}

; Windows'ga O'zbek (kirill) klaviaturasini qo'shish (administrator kerak emas)
AddUzCyrl() {
    ok := RunPS("
    (
    $l = Get-WinUserLanguageList
    if (-not ($l | Where-Object { $_.LanguageTag -like 'uz-Cyrl*' })) { $l.Add('uz-Cyrl-UZ'); Set-WinUserLanguageList $l -Force }
    )")
    MsgBox(ok ? "O'zbek kirill klaviaturasi qo'shildi.`nPastdagi til tugmasida uni tanlab, kirill harflarida yozing — natija yangi alifboda chiqadi."
              : "Qo'shib bo'lmadi. Sozlamalar → Vaqt va til → Til qo'shish → «Узбекча (кирилл)».", APPNAME)
}

MenuMark(item, on) {
    if on
        A_TrayMenu.Check(item)
    else
        A_TrayMenu.Uncheck(item)
}

; Fayllarni o'girish sahifasi: o'rnatilgan bo'lsa — oflayn nusxa, aks holda internetdagi sahifa
OpenConverter() {
    f := A_ScriptDir "\konvertor.html"
    try Run(FileExist(f) ? f : "https://github.com/Dilshodbeta/YangiAlifbo/tree/main/alifbo")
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
    global TRIGGER, CUR_MODE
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
    if !LAYOUTS_READY {
        MenuMark(M_TNEW, TARGET = "yangi")
        MenuMark(M_TKIR, TARGET = "kirill")
        MenuMark(M_KIRIN, KIR_IN)
        MenuMark(M_KIRRU, KIR_RU)
    }
    if LAYOUTS_READY {
        CUR_MODE := "-"   ; WatchMode belgini va matnni yangilaydi
        return
    }
    A_IconTip := APPNAME (A_IsSuspended ? " — o'chiq"
        : TRIGGER ? " — " LangName(TRIGGER) " tanlanganda ishlaydi"
        : " — har doim yoqilgan")
}

; Diagnostika: hozirgi klaviatura, rejim va topilgan klaviaturalar
ShowStatus() {
    global HI_MODE, LAYOUT_MODES, KL_ROOT
    hwnd := WinExist("A")
    tid := hwnd ? DllCall("GetWindowThreadProcessId", "Ptr", hwnd, "Ptr", 0, "UInt") : 0
    hkl := DllCall("GetKeyboardLayout", "UInt", tid, "Ptr") & 0xFFFFFFFF
    names := Map("ly", "Oʻzbek — Yangi alifbo (choy → çoy)", "lk", "Lotindan kirillga (choy → чой)", "ky", "Kirilldan yangi alifboga (чой → çoy)")
    found := ""
    try {
        Loop Reg KL_ROOT, "K" {
            t := RegRead(KL_ROOT "\" A_LoopRegName, "Layout Text", "")
            if LAYOUT_MODES.Has(t)
                found .= "   " StrUpper(A_LoopRegName) "  id=" RegRead(KL_ROOT "\" A_LoopRegName, "Layout Id", "?") "  «" t "»`n"
        }
    }
    m := LayoutMode()
    MsgBox("Hozirgi klaviatura: " Format("{:08X}", hkl) "  (" LangName(hkl & 0xFFFF) ")`n"
        . "Rejim: " (m != "" ? names[m] : "— (bizning klaviatura tanlanmagan)") "`n"
        . "Dastur: " (A_IsSuspended ? "o'chiq (Ctrl+Alt+Y)" : "yoqilgan") "`n`n"
        . "Ro'yxatdan o'tgan klaviaturalar (" HI_MODE.Count " ta tanildi):`n" (found != "" ? found : "   topilmadi`n")
        . "`nKlaviatura tanlangan oynada H belgisini bosib tekshiring.", APPNAME " — holat")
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

    Til ro'yxatida (Win+Probel) uchta klaviatura bor:
      • Oʻzbek — Yangi alifbo : choy, o'g'il → çoy, öğil
      • Lotindan kirillga     : choy, o'g'il → чой, ўғил
      • Kirilldan yangi alifboga (Узбекский кириллица): чой → çoy
      Qaysi biri tanlansa — o'sha ishlaydi. ENG / RUS — oddiy yozish.

    Til tugmasi (Windows pastida, soat yonida):
      • UZB tanlansa — yangi alifbo, ENG / RUS — oddiy yozish.
      • Win+Probel yoki Alt+Shift bilan tilni almashtiring.
      • Boshqa tilni belgilash: o'sha tilni tanlab Ctrl+Alt+L.
      • Menyuda "Faqat tanlangan tilda" belgisini olib tashlasangiz,
        har qanday tilda ishlaydi.

    Kirill → Yangi alifbo (o'zbek kirill klaviaturasida):
        шаҳар → şahar,  чой → çoy,  ўғил → öğil,  ер → yer
      • Menyu → "O'zbek kirill klaviaturasini qo'shish".
      • RUS klaviaturada ham kerak bo'lsa — menyuda belgilang.

    Lotin → Kirill (Ctrl+Alt+K yoki menyudan):
        shahar → шаҳар,  o'g'il → ўғил,  yo'l → йўл,  ekran → экран

    Ctrl+Alt+Y — butunlay yoqish / o'chirish.
    )", APPNAME " — qoidalar")
}
