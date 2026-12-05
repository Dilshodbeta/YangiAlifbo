package uz.yangialifbo.keyboard;

/**
 * Yangi alifbo qoidalari — Android'ga bog'liq emas, shuning uchun alohida sinaladi.
 *   ch → ç   sh → ş   o' → ö   g' → ğ   (katta harflar ham)
 * Muallif: Juraqulov Dilshod
 */
public final class Alifbo {
    private Alifbo() {}

    /** Tutuq belgisining klaviaturadan yoziladigan barcha ko'rinishlari. */
    public static final String APOS = "'`ʻ’‘ʼ";

    public static boolean isApos(char c) {
        return APOS.indexOf(c) >= 0;
    }

    /**
     * Oldingi harf (prev) va yangi bosilgan tugma (cur) birgalikda yangi harf bo'lsa,
     * o'sha harfni qaytaradi, aks holda 0.
     */
    public static char combine(char prev, char cur) {
        if (cur == 'h' || cur == 'H') {
            switch (prev) {
                case 'c': return 'ç';
                case 'C': return 'Ç';
                case 's': return 'ş';
                case 'S': return 'Ş';
            }
        }
        if (isApos(cur)) {
            switch (prev) {
                case 'o': return 'ö';
                case 'O': return 'Ö';
                case 'g': return 'ğ';
                case 'G': return 'Ğ';
            }
        }
        return 0;
    }

    /** Butun matnni o'girish (tugma bosishlarini ketma-ket simulyatsiya qiladi). */
    public static String convert(CharSequence text) {
        StringBuilder sb = new StringBuilder(text.length());
        for (int i = 0; i < text.length(); i++) {
            char cur = text.charAt(i);
            int n = sb.length();
            char r = n > 0 ? combine(sb.charAt(n - 1), cur) : 0;
            if (r != 0) sb.setCharAt(n - 1, r);
            else sb.append(cur);
        }
        return sb.toString();
    }
}
