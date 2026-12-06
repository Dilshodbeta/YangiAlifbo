# YangiAlifbo — Uzbek Alphabet AI Converter Pro

O‘zbek lotin matnini yangi alifboga o‘giradigan brauzer ilovasi.

| Eski | Yangi |
|------|-------|
| Ch / ch | Ç / ç |
| Sh / sh | Ş / ş |
| Oʻ / oʻ | Ö / ö |
| Gʻ / gʻ | Ğ / ğ |

## Imkoniyatlar

- 20 xil apostrof va birlashtiruvchi belgilarni taniydi (`' ’ ‘ \` ´ ʼ ʻ …`)
- Katta/kichik harf saqlanadi; `ma'no`, `a'zo`, `don't` kabi so‘zlar o‘zgarmaydi
- Noaniq holatlar (so‘z oxiridagi apostrof, Ó/Ǵ shakllari, O'Brien kabi ismlar) sariq bilan belgilanadi
- DOCX (kolontitul, izoh, jadval katakchalari bilan), XLSX va TXT fayllarni ochadi
- O‘zgarishlar tarixi: qidiruv, filtr, joylashuv (qator/ustun, xatboshi, katakcha)
- Yangi alifbodagi faylni yuklab olish: TXT, hamda formatlashi saqlangan DOCX/XLSX
- ✍️ Yozish rejimi: odatdagidek yozing, harflar darhol yangi alifboga o‘tadi
- Taqqoslash rejimi, yorug‘/qorong‘i mavzu

Hamma ishlov brauzerda bajariladi, matn hech qayerga yuborilmaydi.

## Uch yo‘nalish

| Yo‘nalish | Siz yozasiz | Chiqadi |
|-----------|-------------|---------|
| Eski lotin → Yangi alifbo | choy, o‘g‘il | çoy, öğil |
| Kirill → Yangi alifbo | чой, ўғил, ер | çoy, öğil, yer |
| Lotin → Kirill | shahar, o‘g‘il, yo‘l | шаҳар, ўғил, йўл |

Konvertorda (fayllar), Android’da (avtomatik rejim va klaviatura) va Windows’da (fon dasturi) ishlaydi.

## Har qanday dasturda yangi alifboda yozish

- **Windows (o‘rnatuvchi):** [`dist/YangiAlifbo-Setup.exe`](dist/) — Keyingi → O‘rnatish; til ro‘yxatiga «Oʻzbek — Yangi alifbo» qo‘shiladi.
- **Windows (ko‘chma):** [`klaviatura/YangiAlifbo.ahk`](klaviatura/) — fonda ishlaydi, odatdagidek `ch, sh, o', g'` yozasiz, ular darhol `ç, ş, ö, ğ` bo‘ladi (Word, Telegram, brauzer…). Windows pastidagi til tugmasida **UZB** tanlanganda ishlaydi, ENG/RUS da oddiy yozadi.
- **Android:** [`android/`](android/) — «Oʻzbek — Yangi alifbo» klaviaturasi (APK: Releases → android-latest).
- **macOS:** [`mac/`](mac/) — «Oʻzbek — Yangi alifbo» klaviatura tartibi, kiritish manbalari ro‘yxatida chiqadi, fon dasturisiz.
- **Brauzer/telefon:** konvertordagi **✍️ Yozish rejimi**.

## Ishga tushirish

Konvertor `alifbo/index.html` da joylashgan — faylni brauzerda oching yoki `node server.js` bilan serverni ishga tushirib `/alifbo/` ga kiring. GitHub Pages yoqilsa:
`https://dilshodbeta.github.io/YangiAlifbo/alifbo/`

## Muallif

Juraqulov Dilshod
