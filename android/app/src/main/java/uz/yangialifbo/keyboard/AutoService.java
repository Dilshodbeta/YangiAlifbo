package uz.yangialifbo.keyboard;

import android.accessibilityservice.AccessibilityService;
import android.content.Context;
import android.content.SharedPreferences;
import android.os.Build;
import android.os.Bundle;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityNodeInfo;
import android.view.inputmethod.InputMethodManager;
import android.view.inputmethod.InputMethodSubtype;

import java.util.Locale;

/**
 * Tizim bo'ylab avto-almashtirish: odatiy klaviatura (Gboard, Samsung, SwiftKey…)
 * bilan yozilgan ch, sh, o', g' istalgan ilovada darhol ç, ş, ö, ğ ga o'giriladi.
 *
 * Ishlash tartibi: yozuv maydonidagi matn o'zgarganda kursor oldidagi oxirgi
 * bir necha harf tekshiriladi va kerak bo'lsa almashtiriladi. Parol maydonlariga
 * tegilmaydi. Matn hech qayerga yuborilmaydi va saqlanmaydi (internet ruxsati yo'q).
 * Muallif: Juraqulov Dilshod
 */
public class AutoService extends AccessibilityService {

    public static final String PREFS = "yangi";
    public static final String KEY_ON = "sys_on";        // yoqilgan/o'chirilgan
    public static final String KEY_UZ_ONLY = "uz_only";  // faqat o'zbek tilidagi klaviaturada
    public static final String KEY_TARGET = "target";    // 0 — yangi alifbo, 1 — kirill
    public static final String KEY_KIRILL_IN = "kir_in"; // kirill yozuvni ham yangi alifboga o'girish

    /** Sozlamalardan hozirgi yo'nalish (Alifbo.YANGI / KIRILL / LOTIN_YANGI). */
    public static int target(SharedPreferences p) {
        if (p.getInt(KEY_TARGET, 0) == Alifbo.KIRILL) return Alifbo.KIRILL;
        return p.getBoolean(KEY_KIRILL_IN, true) ? Alifbo.YANGI : Alifbo.LOTIN_YANGI;
    }

    /** Kursor oldidan nechta harf tekshiriladi (tez yozishda ikki juft ham ulgursin). */
    private static final int WINDOW = 3;

    private SharedPreferences prefs;

    @Override
    protected void onServiceConnected() {
        super.onServiceConnected();
        prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    @Override
    public void onAccessibilityEvent(AccessibilityEvent e) {
        if (e == null || e.getEventType() != AccessibilityEvent.TYPE_VIEW_TEXT_CHANGED) return;
        if (prefs == null) prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        if (!prefs.getBoolean(KEY_ON, true)) return;
        if (prefs.getBoolean(KEY_UZ_ONLY, false) && !uzbekKeyboard()) return;

        AccessibilityNodeInfo n = e.getSource();
        if (n == null) return;
        try {
            if (n.isPassword() || !n.isEditable()) return;
            if (Build.VERSION.SDK_INT >= 26 && n.isShowingHintText()) return;
            CharSequence t = n.getText();
            if (t == null || t.length() < 1) return;

            int start = n.getTextSelectionStart(), end = n.getTextSelectionEnd();
            if (end < 0 || end > t.length()) end = start = t.length();
            if (start != end || end < 1) return; // matn belgilangan bo'lsa tegmaymiz

            int from = Math.max(0, end - WINDOW);
            String seg = t.subSequence(from, end).toString();
            char before = from > 0 ? t.charAt(from - 1) : 0;
            String conv = Alifbo.convert(seg, target(prefs), before);
            if (conv.equals(seg)) return;

            String text = t.subSequence(0, from) + conv + t.subSequence(end, t.length());
            int cursor = from + conv.length();

            Bundle args = new Bundle();
            args.putCharSequence(AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE, text);
            if (n.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)) {
                Bundle sel = new Bundle();
                sel.putInt(AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_START_INT, cursor);
                sel.putInt(AccessibilityNodeInfo.ACTION_ARGUMENT_SELECTION_END_INT, cursor);
                n.performAction(AccessibilityNodeInfo.ACTION_SET_SELECTION, sel);
            }
        } catch (RuntimeException ignored) {
            // ba'zi ilovalar maydonni o'zgartirishga ruxsat bermaydi — jim o'tkazib yuboramiz
        } finally {
            if (Build.VERSION.SDK_INT < 33) n.recycle();
        }
    }

    /** Hozirgi klaviatura o'zbek tilidami (Gboard'da 🌐 bilan tanlangan til). */
    private boolean uzbekKeyboard() {
        try {
            InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
            InputMethodSubtype st = imm == null ? null : imm.getCurrentInputMethodSubtype();
            if (st == null) return true; // aniqlab bo'lmasa — ishlayveradi
            String tag = Build.VERSION.SDK_INT >= 24 ? st.getLanguageTag() : "";
            if (tag == null || tag.isEmpty()) tag = st.getLocale();
            return tag != null && tag.toLowerCase(Locale.ROOT).startsWith("uz");
        } catch (RuntimeException ex) {
            return true;
        }
    }

    @Override
    public void onInterrupt() {}
}
