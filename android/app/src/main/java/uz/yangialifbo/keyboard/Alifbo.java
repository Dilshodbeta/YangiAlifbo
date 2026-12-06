package uz.yangialifbo.keyboard;

import java.util.HashMap;
import java.util.Locale;
import java.util.Map;

/**
 * Yangi alifbo qoidalari — Android'ga bog'liq emas, shuning uchun alohida sinaladi.
 * Uch yo'nalish (brauzerdagi konvertor va Windows dasturi bilan bir xil qoidalar):
 *   YANGI  — eski lotin: ch → ç, sh → ş, o' → ö, g' → ğ; kirill: ш → ş, ч → ç, ў → ö, ғ → ğ …
 *   KIRILL — lotin → kirill: sh → ш, ch → ч, o' → ў, g' → ғ, ya → я, yo → ё …
 * Muallif: Juraqulov Dilshod
 */
public final class Alifbo {
    private Alifbo() {}

    public static final int YANGI = 0, KIRILL = 1, LOTIN_YANGI = 2; // 2 — faqat eski lotin (kirillga tegmaydi)

    /** Tutuq belgisining klaviaturadan yoziladigan barcha ko'rinishlari. */
    public static final String APOS = "'`ʻ’‘ʼ";

    public static boolean isApos(char c) {
        return APOS.indexOf(c) >= 0;
    }

    /** Bitta qadam natijasi: oldingi harf o'chiriladimi va nima yoziladi. */
    public static final class Step {
        public final boolean del;
        public final String ins;
        Step(boolean del, String ins) { this.del = del; this.ins = ins; }
    }

    // ---------- eski lotin → yangi ----------
    /** Oldingi harf (prev) va bosilgan tugma (cur) birgalikda yangi harf bo'lsa — o'sha harf, aks holda 0. */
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

    // ---------- kirill → yangi ----------
    private static final Map<Character, String> KY = new HashMap<>();
    // ---------- lotin → kirill ----------
    private static final Map<Character, String> LK = new HashMap<>();
    private static final Map<String, String> LKP = new HashMap<>(); // "oldingi+tugma" → natija

    static {
        String[] ky = {"а","a","б","b","в","v","г","g","д","d","е","e","ё","yo","ж","j","з","z","и","i","й","y",
                "к","k","л","l","м","m","н","n","о","o","п","p","р","r","с","s","т","t","у","u","ф","f","х","x",
                "ц","ts","ч","ç","ш","ş","щ","şç","ъ","ʼ","ы","i","ь","","э","e","ю","yu","я","ya","ў","ö",
                "қ","q","ғ","ğ","ҳ","h"};
        for (int i = 0; i < ky.length; i += 2) KY.put(ky[i].charAt(0), ky[i + 1]);
        String[] lk = {"a","а","b","б","c","ц","d","д","e","е","f","ф","g","г","h","ҳ","i","и","j","ж","k","к",
                "l","л","m","м","n","н","o","о","p","п","q","қ","r","р","s","с","t","т","u","у","v","в","w","в",
                "x","х","y","й","z","з"};
        for (int i = 0; i < lk.length; i += 2) LK.put(lk[i].charAt(0), lk[i + 1]);
        String[] p = {"сh","ш","цh","ч","о'","ў","г'","ғ","йa","я","йu","ю","йo","ё","йe","е","ё'","йў"};
        for (int i = 0; i < p.length; i += 2) LKP.put(p[i], p[i + 1]);
    }

    private static final String LAT_VOWELS = "aeiouöAEIOUÖ";

    private static boolean isUp(char c) { return Character.isUpperCase(c); }

    private static String cap(String r, boolean all) {
        if (r.isEmpty()) return r;
        return all ? r.toUpperCase(Locale.ROOT) : Character.toUpperCase(r.charAt(0)) + r.substring(1);
    }

    public static boolean isCyrillic(char c) {
        return KY.containsKey(Character.toLowerCase(c));
    }

    /** Kirill harfini yangi alifboga: е so'z boshida va unlidan keyin «ye», ц so'z boshida «s». */
    static String kyChar(char prev, char c) {
        char lo = Character.toLowerCase(c);
        String r = KY.get(lo);
        if (r == null) return null;
        boolean prevLetter = prev != 0 && Character.isLetter(prev);
        if (lo == 'е') r = (!prevLetter || LAT_VOWELS.indexOf(prev) >= 0 || prev == 'ʼ') ? "ye" : "e";
        if (lo == 'ц') r = prevLetter ? "ts" : "s";
        if (c != lo) r = cap(r, prevLetter && isUp(prev));
        return r;
    }

    /**
     * Bitta tugma bosish: prev — ekrandagi oldingi harf (0 — yo'q), c — bosilgan tugma.
     * null — hech narsa o'zgarmaydi.
     */
    public static Step step(char prev, char c, int target) {
        if (target == KIRILL) {
            char cl = Character.toLowerCase(c);
            char key = isApos(c) ? '\'' : cl;
            if (prev != 0) {
                String r = LKP.get("" + Character.toLowerCase(prev) + key);
                if (r != null) {
                    if (isUp(prev)) r = cap(r, isUp(c));
                    return new Step(true, r);
                }
            }
            if (key == '\'') return prev != 0 && Character.isLetter(prev) ? new Step(false, "ъ") : null;
            String r = LK.get(cl);
            if (r == null) return null;
            if (cl == 'e' && (prev == 0 || !Character.isLetter(prev))) r = "э";
            if (c != cl) r = r.toUpperCase(Locale.ROOT);
            return new Step(false, r);
        }
        if (target == YANGI) {
            String k = kyChar(prev, c);
            if (k != null) return new Step(false, k);
        }
        char r = combine(prev, c);
        return r != 0 ? new Step(true, String.valueOf(r)) : null;
    }

    /** Matnni tugma bosishlarini ketma-ket simulyatsiya qilib o'giradi. prev — matndan oldingi harf. */
    public static String convert(CharSequence text, int target, char prev) {
        StringBuilder sb = new StringBuilder(text.length() + 8);
        for (int i = 0; i < text.length(); i++) {
            char c = text.charAt(i);
            int n = sb.length();
            char p = n > 0 ? sb.charAt(n - 1) : prev;
            Step s = step(p, c, target);
            if (s == null) { sb.append(c); continue; }
            if (s.del && n > 0) sb.setLength(n - 1);
            sb.append(s.ins);
        }
        return sb.toString();
    }

    /** Eski lotin → yangi alifbo (avvalgi API). */
    public static String convert(CharSequence text) {
        return convert(text, YANGI, (char) 0);
    }
}
