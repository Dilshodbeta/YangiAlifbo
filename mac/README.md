# YangiAlifbo — macOS klaviaturasi

Kiritish manbalari ro‘yxatida (ABC, Russian yonida) **«Oʻzbek — Yangi alifbo»** nomi bilan chiqadi. Odatdagidek yozasiz — harflar o‘zi o‘giriladi. Fonda dastur ishlamaydi, ruxsat so‘ramaydi.

| Siz yozasiz | Chiqadi |
|-------------|---------|
| ch / Ch / CH | ç / Ç |
| sh / Sh / SH | ş / Ş |
| o' / O' | ö / Ö |
| g' / G' | ğ / Ğ |

Qo‘shimcha: **Option+c / s / o / g** → ç ş ö ğ (Option+Shift → katta harf).
Tugmalar joylashuvi ABC (US) bilan bir xil; Cmd+C, Cmd+V kabi tezkor tugmalar odatdagidek ishlaydi.

**Bilish kerak:** `c`, `s`, `o`, `g` bosilganda harf keyingi tugmani bosguncha ko‘rinmaydi — Mac shu paytda `h` yoki `'` kelishini kutadi. Keyingi harfni bosishingiz bilan ikkalasi birga chiqadi. `ma'no`, `mashhur` (maşhur) kabi so‘zlar to‘g‘ri yoziladi.

## O‘rnatish

1. `YangiAlifbo-mac.zip` ni oching.
2. `install.command` ni **o‘ng tugma → Open (Ochish)** bilan ishga tushiring (birinchi marta macOS «noma’lum dasturchi» deb so‘raydi — **Open** ni bosing).
3. Tizimdan chiqib qayta kiring (yoki Mac’ni qayta yoqing).
4. **System Settings → Keyboard → Text Input → Edit… → «+» → Others → «Oʻzbek — Yangi alifbo» → Add**.
5. Tilni menyu satridan (yuqori o‘ngda, Ö belgisi) yoki **Ctrl+Probel** / **🌐** tugmasi bilan almashtiring.

### Skriptsiz o‘rnatish

Finder → **Go → Go to Folder…** (Shift+Cmd+G) → `~/Library/Keyboard Layouts` → `YangiAlifbo.keylayout` va `YangiAlifbo.icns` ni shu papkaga torting. So‘ng 3–5-qadamlar.

### O‘chirish

`uninstall.command` ni ishga tushiring yoki yuqoridagi papkadan ikki faylni o‘chiring.

## Dasturchilar uchun

`YangiAlifbo.keylayout` ni `build_keylayout.py` yaratadi (o‘z-o‘zini tekshiruvchi testlari bilan): `python3 build_keylayout.py`.

Muallif: Juraqulov Dilshod
