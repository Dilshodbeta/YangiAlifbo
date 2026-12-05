# YangiAlifbo Klaviatura (Windows)

Odatdagidek yozing — harflar o‘zi yangi alifboga o‘tadi. Hamma dasturda ishlaydi: Word, Excel, Telegram, brauzer, Bloknot va boshqalar.

| Siz yozasiz | Ekranda chiqadi |
|-------------|-----------------|
| ch / Ch / CH | ç / Ç |
| sh / Sh / SH | ş / Ş |
| o' / O' | ö / Ö |
| g' / G' | ğ / Ğ |

Tutuq belgisi sifatida `'` `` ` `` `‘` `’` `ʻ` `ʼ` hammasi taniladi. `ma'no`, `a'zo` kabi so‘zlar o‘zgarmaydi. Kirill harflarida yozilgan matnga ta’sir qilmaydi.

## Windows pastidagi til tugmasi bilan ishlash

Dastur soat yonidagi til tugmasiga bog‘langan:

| Tugmada | Natija |
|---------|--------|
| **UZB** | `ch, sh, o', g'` → `ç, ş, ö, ğ` |
| ENG, RUS | oddiy yozish, hech narsa o‘zgarmaydi |

Tilni odatdagidek **Win+Probel** yoki **Alt+Shift** bilan almashtirasiz — inglizcha yozganda ENG ga o‘ting, xolos.

### 1. Til ro‘yxatiga «Oʻzbek — Yangi alifbo» qo‘shish (bir marta)

Dastur birinchi marta ishga tushganda o‘zi so‘raydi — **Ha** ni bosing va administrator ruxsatini bering. Keyinroq ham qilish mumkin: soat yonidagi belgini o‘ng tugma bilan bosing → **Til ro‘yxatiga qo‘shish: «Oʻzbek — Yangi alifbo»**.

Natijada pastdagi til ro‘yxatida ENG, RUS yonida **UZB — Oʻzbek — Yangi alifbo** paydo bo‘ladi. Texnik tomoni: Windows’ning standart US klaviaturasi (KBDUS.DLL) shu nom bilan ro‘yxatdan o‘tkaziladi va O‘zbek (lotin) tiliga qo‘shiladi; dastur shu tanlanganda harflarni o‘giradi. Olib tashlash: menyu → **Til ro‘yxatidan olib tashlash**.

### 2. Dasturni o‘rnatish

1. **AutoHotkey v2** ni o‘rnating (bepul): https://www.autohotkey.com
2. `YangiAlifbo.ahk` ni ikki marta bosing — soat yonida belgi paydo bo‘ladi.
3. Belgini o‘ng tugma bilan bosing → **Windows bilan birga ishga tushirish**.

Dastur UZB tilini o‘zi topadi. UZB qo‘shilmagan bo‘lsa, har doim (har qanday tilda) ishlaydi.

### Boshqa tilga bog‘lash

Istalgan tilni (masalan, TUR yoki o‘zingizning maxsus klaviaturangizni) tanlab **Ctrl+Alt+L** bosing — yangi alifbo shu tilda ishlaydi. Menyudagi «Faqat tanlangan tilda» belgisini olib tashlasangiz, har qanday tilda ishlaydi.

### EXE qilish (AutoHotkey o‘rnatmasdan tarqatish)

AutoHotkey o‘rnatilgan kompyuterda `YangiAlifbo.ahk` ni o‘ng tugma bilan bosing → **Compile Script**. Hosil bo‘lgan `YangiAlifbo.exe` ni boshqa kompyuterlarga hech narsa o‘rnatmasdan tarqatish mumkin.

## Boshqaruv

- **Ctrl+Alt+Y** — butunlay yoqish / o‘chirish
- **Ctrl+Alt+L** — hozirgi tilni «yangi alifbo tili» qilib belgilash
- Tray menyusi: yoqish/o‘chirish, faqat tanlangan tilda, avtomatik ishga tushirish, qoidalar, chiqish

## Telefon va brauzer

Dastur o‘rnatib bo‘lmaydigan joyda konvertor sahifasidagi **✍️ Yozish rejimi** dan foydalaning (`alifbo/index.html`): yozganingiz darhol yangi alifboga o‘tadi, keyin **Yangisini nusxalash** bilan istalgan joyga qo‘yasiz.

Muallif: Juraqulov Dilshod
