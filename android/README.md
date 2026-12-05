# YangiAlifbo — Android klaviaturasi

Telefonning klaviaturalar ro‘yxatida **«Oʻzbek — Yangi alifbo»** nomi bilan chiqadi. Istalgan ilovada (Telegram, WhatsApp, SMS…) odatdagidek yozasiz:

| Yozasiz | Chiqadi |
|---------|---------|
| ch / Ch | ç / Ç |
| sh / Sh | ş / Ş |
| o' / O' | ö / Ö |
| g' / G' | ğ / Ğ |

- Yuqori qatorda **ö ğ ş ç ʻ** tugmalari ham bor.
- Inglizcha «ch» kerak bo‘lsa — ç chiqqach darhol **⌫** bosing, «ch» qaytadi.
- **ch→ç** tugmasi almashtirishni yoqadi/o‘chiradi.
- **Probelni bosib turish** — boshqa klaviaturaga o‘tish.
- Internet ruxsati yo‘q: yozilgan matn hech qayerga yuborilmaydi.

## O‘rnatish

1. [Releases → android-latest](../../releases/tag/android-latest) dan `YangiAlifbo-Klaviatura.apk` ni yuklab oling va oching
   (telefon «noma’lum manbalar»ga ruxsat so‘raydi — ruxsat bering).
2. **YangiAlifbo** ilovasini oching → **1. Klaviaturani yoqish** → ro‘yxatda «Oʻzbek — Yangi alifbo» ni yoqing.
3. **2. Klaviaturani tanlash** → «Oʻzbek — Yangi alifbo».

## Yig‘ish

GitHub Actions har `android/` o‘zgarishida APK ni avtomatik yig‘adi (`.github/workflows/android.yml`).
Mahalliy: Android Studio’da `android/` papkasini oching yoki `gradle assembleRelease`.

**Doimiy imzo kaliti (tavsiya etiladi):** kalitsiz har yig‘ishda yangi debug kalit ishlatiladi va yangilashda ilovani avval o‘chirish kerak bo‘ladi. Kalit yarating:

```
keytool -genkeypair -v -keystore release.jks -alias yangi -keyalg RSA -keysize 2048 -validity 10000
base64 -w0 release.jks
```

va repo **Settings → Secrets and variables → Actions** ga qo‘shing: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. Kalit faylini hech qachon repoga qo‘ymang.

Muallif: Juraqulov Dilshod
