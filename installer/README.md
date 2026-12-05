# YangiAlifbo — Windows o‘rnatuvchisi

`dist/YangiAlifbo-Setup.exe` — oddiy o‘rnatuvchi: **Keyingi → O‘rnatish → Tayyor**.

U nima qiladi:
- dasturni `C:\Program Files\YangiAlifbo` ga o‘rnatadi;
- til ro‘yxatiga (ENG, RUS yoniga) **«Oʻzbek — Yangi alifbo»** ni qo‘shadi;
- Windows bilan birga ishga tushadigan qiladi;
- Пуск menyusiga va «Приложения» (o‘chirish) ro‘yxatiga qo‘shadi.

## Yig‘ish (Linux yoki Windows, NSIS 3)

```
mkdir build
# build/YangiAlifbo.exe  — AutoHotkey v2 64-bit (AutoHotkey64.exe) nomi o‘zgartirilgan
# build/YangiAlifbo.ahk  — ../klaviatura/YangiAlifbo.ahk
# build/Qollanma.txt     — foydalanuvchi qo‘llanmasi
makensis YangiAlifbo.nsi
```

AutoHotkey exe yonidagi bir xil nomli `.ahk` faylni o‘zi ishga tushiradi, shuning uchun alohida kompilyatsiya kerak emas.

Muallif: Juraqulov Dilshod
