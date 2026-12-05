#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent

; ============================================================
;  YangiAlifbo Klaviatura — muallif: Juraqulov Dilshod
;  Odatdagidek yozing, harflar o'zi yangi alifboga o'tadi:
;      ch -> ç    sh -> ş    o' -> ö    g' -> ğ
;  Barcha dasturlarda ishlaydi: Word, Excel, Telegram, brauzer...
;  Ctrl+Alt+Y — yoqish / o'chirish (inglizcha yozganda o'chiring)
; ============================================================

APPNAME := "YangiAlifbo"
LNK     := A_Startup "\YangiAlifbo.lnk"
M_ON    := "Yoqilgan   (Ctrl+Alt+Y)"
M_START := "Windows bilan birga ishga tushirish"

; ' va ` odatda "so'z oxiri" belgilari — ularni chiqarib tashlaymiz,
; aks holda o' / g' birikmalari tanilmaydi
#Hotstring EndChars -()[]{}:;"/\,.?!`n`s`t

; Opsiyalar:  *  — darhol almashtiradi (probel kutmaydi)
;             ?  — so'z ichida ham ishlaydi
;             C  — katta/kichik harf aniq farqlanadi
;             T  — matn sifatida yuboriladi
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

; ---------- tray menyusi ----------
A_TrayMenu.Delete()
A_TrayMenu.Add(M_ON, (*) => Toggle())
A_TrayMenu.Add(M_START, (*) => ToggleStartup())
A_TrayMenu.Add()
A_TrayMenu.Add("Qoidalar", (*) => ShowRules())
A_TrayMenu.Add("Chiqish", (*) => ExitApp())
A_TrayMenu.Default := M_ON
UpdateMenu()
TrayTip("Odatdagidek yozing: ch, sh, o', g' o'zi ç, ş, ö, ğ bo'ladi.`nO'chirish: Ctrl+Alt+Y", APPNAME " yoqildi")

#SuspendExempt
^!y::Toggle()
#SuspendExempt False

Toggle() {
    Suspend(-1)
    UpdateMenu()
    ToolTip(A_IsSuspended ? "YangiAlifbo: O'CHIQ — oddiy yozish" : "YangiAlifbo: YOQILGAN — ç ş ö ğ")
    SetTimer(() => ToolTip(), -1300)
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

UpdateMenu() {
    if A_IsSuspended
        A_TrayMenu.Uncheck(M_ON)
    else
        A_TrayMenu.Check(M_ON)
    if FileExist(LNK)
        A_TrayMenu.Check(M_START)
    else
        A_TrayMenu.Uncheck(M_START)
    A_IconTip := APPNAME (A_IsSuspended ? " — o'chiq" : " — yoqilgan (Ctrl+Alt+Y)")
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

    Inglizcha yoki boshqa lotin yozuvli tilda yozganda
    (chat, show...) Ctrl+Alt+Y bilan vaqtincha o'chiring.
    Kirill harflarida yozganda hech narsa o'zgarmaydi.
    )", APPNAME " — qoidalar")
}
