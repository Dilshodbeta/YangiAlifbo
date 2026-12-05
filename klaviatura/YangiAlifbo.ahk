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

; sozlamalar: TRIGGER = 0 -> har doim, aks holda shu til tanlanganda
TRIGGER := Integer(IniRead(INI, "main", "trigger", HasLang(UZ_LATN) ? UZ_LATN : 0))

M_ON    := "Yoqilgan   (Ctrl+Alt+Y)"
M_LANG  := "Faqat tanlangan tilda"
M_SET   := "Hozirgi tilni belgilash   (Ctrl+Alt+L)"
M_START := "Windows bilan birga ishga tushirish"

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
A_TrayMenu.Add(M_START, (*) => ToggleStartup())
A_TrayMenu.Add()
A_TrayMenu.Add("Qoidalar", (*) => ShowRules())
A_TrayMenu.Add("Chiqish", (*) => ExitApp())
A_TrayMenu.Default := M_ON
UpdateMenu()
TrayTip(TRIGGER
    ? "Pastdagi til tugmasida " LangName(TRIGGER) " tanlanganda ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi."
    : "Odatdagidek yozing: ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi.`nO'chirish: Ctrl+Alt+Y", APPNAME " ishga tushdi")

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
    if FileExist(LNK)
        A_TrayMenu.Check(M_START)
    else
        A_TrayMenu.Uncheck(M_START)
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
