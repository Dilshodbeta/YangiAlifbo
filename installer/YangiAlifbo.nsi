; ============================================================
;  YangiAlifbo — Windows o'rnatuvchisi (NSIS)
;  Muallif: Juraqulov Dilshod
;  Yig'ish:  makensis YangiAlifbo.nsi   ->  YangiAlifbo-Setup.exe
;  build/ papkasida bo'lishi kerak: YangiAlifbo.exe (AutoHotkey v2 64-bit,
;  nomi o'zgartirilgan), YangiAlifbo.ahk, Qollanma.txt
; ============================================================
Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "LogicLib.nsh"
!include "FileFunc.nsh"

!define APP      "YangiAlifbo"
!define APPNAME  "YangiAlifbo — yangi alifbo klaviaturasi"
!define VERSION  "1.5.0"
!define AUTHOR   "Juraqulov Dilshod"
!define UNKEY    "Software\Microsoft\Windows\CurrentVersion\Uninstall\${APP}"
!define RUNKEY   "Software\Microsoft\Windows\CurrentVersion\Run"

Name "${APPNAME}"
OutFile "YangiAlifbo-Setup.exe"
InstallDir "$PROGRAMFILES64\${APP}"
RequestExecutionLevel admin
SetCompressor /SOLID lzma
BrandingText "${APP} ${VERSION} · ${AUTHOR}"

VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "FileDescription" "${APPNAME} — o'rnatuvchi"
VIAddVersionKey "CompanyName" "${AUTHOR}"
VIAddVersionKey "LegalCopyright" "© ${AUTHOR}"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"

!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "YangiAlifbo o'rnatuvchisi"
!define MUI_WELCOMEPAGE_TEXT "Windows til ro'yxatiga (ENG, RUS yoniga) uchta klaviatura qo'shiladi:$\r$\n$\r$\n  • Oʻzbek — Yangi alifbo:  choy, o'g'il → çoy, öğil$\r$\n  • Lotindan kirillga:  choy, o'g'il → чой, ўғил$\r$\n  • Kirilldan yangi alifboga (Узбекский кириллица):  чой, ўғил → çoy, öğil$\r$\n$\r$\nQaysi biri tanlansa — o'sha ishlaydi. ENG / RUS — oddiy yozish. Tilni Win+Probel bilan almashtirasiz.$\r$\n$\r$\nWord/Excel fayllar uchun «YangiAlifbo Konvertor» ham o'rnatiladi.$\r$\n$\r$\nDavom etish uchun «Keyingi» ni bosing."
!define MUI_FINISHPAGE_TITLE "Tayyor!"
!define MUI_FINISHPAGE_TEXT "Til ro'yxatiga uchta klaviatura qo'shildi: «Oʻzbek — Yangi alifbo», «Lotindan kirillga» (Узбекский латиница) va «Kirilldan yangi alifboga» (Узбекский кириллица).$\r$\n$\r$\nPastdagi til tugmasini bosing (yoki Win+Probel) va uni tanlang.$\r$\n$\r$\nRo'yxatda ko'rinmasa, tizimdan chiqib qayta kiring."
!define MUI_FINISHPAGE_RUN "$INSTDIR\YangiAlifbo.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Hozir ishga tushirish"
!define MUI_FINISHPAGE_SHOWREADME "$INSTDIR\Qollanma.txt"
!define MUI_FINISHPAGE_SHOWREADME_TEXT "Qo'llanmani ochish"
!define MUI_FINISHPAGE_SHOWREADME_NOTCHECKED

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "Uzbek"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "YangiAlifbo 64-bit Windows talab qiladi."
    Abort
  ${EndIf}
  SetRegView 64
FunctionEnd

Function un.onInit
  SetRegView 64
FunctionEnd

Section "Install"
  ; ishlab turgan eski nusxalarni yopish
  nsExec::Exec 'taskkill /F /IM YangiAlifbo.exe'
  Sleep 500

  SetOutPath "$INSTDIR"
  File "build\YangiAlifbo.exe"
  File "build\YangiAlifbo.ahk"
  File "build\Qollanma.txt"
  File "build\konvertor.html"
  SetOutPath "$INSTDIR\icons"
  File "build\icons\mode_ly.ico"
  File "build\icons\mode_lk.ico"
  File "build\icons\mode_ky.ico"
  File "build\icons\mode_off.ico"
  SetOutPath "$INSTDIR"
  File "add_layout.ps1"
  File "remove_layout.ps1"
  FileOpen $0 "$INSTDIR\installed.txt" w
  FileWrite $0 "${VERSION}"
  FileClose $0

  ; eski sozlama va ko'chma nusxaning avtomatik ishga tushirish yorlig'i
  SetShellVarContext current
  Delete "$APPDATA\YangiAlifbo.ini"
  Delete "$SMSTARTUP\YangiAlifbo.lnk"

  ; klaviaturani ro'yxatdan o'tkazish va til ro'yxatiga qo'shish
  DetailPrint "Uchta klaviatura til ro'yxatiga qo'shilmoqda…"
  ${DisableX64FSRedirection}
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\add_layout.ps1" "$INSTDIR"'
  Pop $1
  ${EnableX64FSRedirection}
  ${If} $1 != 0
    MessageBox MB_ICONEXCLAMATION "Til ro'yxatiga qo'shishda xato yuz berdi (kod $1).$\r$\nDastur baribir o'rnatildi — UZB tilini qo'lda qo'shishingiz mumkin."
  ${EndIf}

  ; Windows bilan birga ishga tushish (barcha foydalanuvchilar)
  WriteRegStr HKLM "${RUNKEY}" "${APP}" '"$INSTDIR\YangiAlifbo.exe"'

  ; Start menyusi
  SetShellVarContext all
  CreateDirectory "$SMPROGRAMS\${APP}"
  CreateShortcut "$SMPROGRAMS\${APP}\YangiAlifbo.lnk" "$INSTDIR\YangiAlifbo.exe"
  CreateShortcut "$SMPROGRAMS\${APP}\YangiAlifbo Konvertor.lnk" "$INSTDIR\konvertor.html" "" "$INSTDIR\YangiAlifbo.exe" 0
  CreateShortcut "$DESKTOP\YangiAlifbo Konvertor.lnk" "$INSTDIR\konvertor.html" "" "$INSTDIR\YangiAlifbo.exe" 0
  CreateShortcut "$SMPROGRAMS\${APP}\Qo'llanma.lnk" "$INSTDIR\Qollanma.txt"
  CreateShortcut "$SMPROGRAMS\${APP}\O'chirish.lnk" "$INSTDIR\Uninstall.exe"

  ; «Programmalar va komponentlar» ro'yxati
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  WriteRegStr HKLM "${UNKEY}" "DisplayName" "${APPNAME}"
  WriteRegStr HKLM "${UNKEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "${UNKEY}" "Publisher" "${AUTHOR}"
  WriteRegStr HKLM "${UNKEY}" "DisplayIcon" "$INSTDIR\YangiAlifbo.exe"
  WriteRegStr HKLM "${UNKEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKLM "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  ; «Ilovalar» ro'yxatida haqiqiy hajm ko'rinsin (aks holda Windows taxmin qiladi)
  ${GetSize} "$INSTDIR" "/S=0K" $0 $1 $2
  IntFmt $0 "0x%08X" $0
  WriteRegDWORD HKLM "${UNKEY}" "EstimatedSize" "$0"
  WriteRegDWORD HKLM "${UNKEY}" "NoModify" 1
  WriteRegDWORD HKLM "${UNKEY}" "NoRepair" 1
SectionEnd

Section "Uninstall"
  nsExec::Exec 'taskkill /F /IM YangiAlifbo.exe'
  Sleep 500
  ${DisableX64FSRedirection}
  nsExec::ExecToLog 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\remove_layout.ps1" "$INSTDIR"'
  ${EnableX64FSRedirection}

  DeleteRegValue HKLM "${RUNKEY}" "${APP}"
  DeleteRegKey HKLM "${UNKEY}"
  SetShellVarContext all
  RMDir /r "$SMPROGRAMS\${APP}"
  Delete "$DESKTOP\YangiAlifbo Konvertor.lnk"
  SetShellVarContext current
  Delete "$APPDATA\YangiAlifbo.ini"
  Delete "$INSTDIR\YangiAlifbo.exe"
  Delete "$INSTDIR\YangiAlifbo.ahk"
  Delete "$INSTDIR\Qollanma.txt"
  Delete "$INSTDIR\konvertor.html"
  RMDir /r "$INSTDIR\icons"
  Delete "$INSTDIR\add_layout.ps1"
  Delete "$INSTDIR\remove_layout.ps1"
  Delete "$INSTDIR\klid.txt"
  Delete "$INSTDIR\installed.txt"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
