package uz.yangialifbo.keyboard;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.RectF;
import android.os.Handler;
import android.os.Looper;
import android.util.SparseArray;
import android.view.HapticFeedbackConstants;
import android.view.MotionEvent;
import android.view.View;

import java.util.ArrayList;
import java.util.List;

/**
 * Klaviatura ko'rinishi: tugmalarni Canvas'da chizadi va bosishlarni qabul qiladi.
 * Bir nechta barmoq bilan tez yozish, ⌫ ni bosib turib o'chirish va
 * probelni bosib turib klaviaturani almashtirish qo'llab-quvvatlanadi.
 */
public class KeyboardView extends View {

    // maxsus tugma kodlari
    public static final int SHIFT = -1, MODE = -2, ENTER = -4, DEL = -5, SWITCH = -6, AUTO = -7, SPACE = 32;

    public interface Listener {
        void onKey(Key key);
        void onLongSpace();
    }

    public static class Key {
        final String label;   // ko'rinadigan yozuv
        final String text;    // yoziladigan matn (harf/belgi), maxsus tugmada null
        final int code;
        final float weight;
        final boolean special;
        final RectF rect = new RectF();

        Key(String label, String text, int code, float weight, boolean special) {
            this.label = label; this.text = text; this.code = code; this.weight = weight; this.special = special;
        }
    }

    public interface State {
        int shift();          // 0 — yo'q, 1 — bir martalik, 2 — Caps Lock
        boolean auto();       // avto-almashtirish yoqilganmi
        boolean symbols();    // raqam/belgi sahifasi
        boolean showSwitch(); // 🌐 tugmasi kerakmi
        String enterLabel();
    }

    private final float dp;
    private final Paint keyPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint textPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint smallPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Handler handler = new Handler(Looper.getMainLooper());
    private final SparseArray<Key> active = new SparseArray<>();
    private final List<List<Key>> rows = new ArrayList<>();
    private Listener listener;
    private State state;
    private boolean longSpaceFired;
    private Key repeatKey;

    private static final int BG = 0xFF1C1D22, KEY = 0xFF3B3D46, KEY_SPECIAL = 0xFF2A2C33,
            KEY_PRESSED = 0xFF5A5D69, ACCENT = 0xFF4F46E5, NEW = 0xFF2F3A2F, TEXT = 0xFFFFFFFF,
            TEXT_DIM = 0xFFB4B8C4, GREEN = 0xFF8BE39B;

    public KeyboardView(Context ctx) {
        super(ctx);
        dp = ctx.getResources().getDisplayMetrics().density;
        textPaint.setColor(TEXT);
        textPaint.setTextAlign(Paint.Align.CENTER);
        smallPaint.setColor(TEXT_DIM);
        smallPaint.setTextAlign(Paint.Align.CENTER);
        setBackgroundColor(BG);
        setHapticFeedbackEnabled(true);
    }

    public void setListener(Listener l) { listener = l; }

    public void setState(State s) { state = s; rebuild(); }

    /** Holat o'zgarganda (Shift, sahifa) tugmalarni qayta quradi. */
    public void rebuild() {
        rows.clear();
        boolean sym = state != null && state.symbols();
        boolean up = state != null && state.shift() > 0;

        // 1-qator: yangi harflar va avto-almashtirish tugmasi
        List<Key> r0 = new ArrayList<>();
        for (String s : new String[]{"ö", "ğ", "ş", "ç"}) {
            String t = up ? s.toUpperCase(java.util.Locale.ROOT) : s;
            r0.add(new Key(t, t, 0, 1f, false));
        }
        r0.add(new Key("ʻ", "ʻ", 0, 1f, false));
        r0.add(new Key("AVTO", null, AUTO, 1.6f, true));
        rows.add(r0);

        if (!sym) {
            rows.add(letters("qwertyuiop", up));
            List<Key> r2 = letters("asdfghjkl", up);
            r2.add(new Key("'", "'", 0, 1f, false));
            rows.add(r2);
            List<Key> r3 = new ArrayList<>();
            r3.add(new Key(state != null && state.shift() == 2 ? "⇪" : "⇧", null, SHIFT, 1.5f, true));
            r3.addAll(letters("zxcvbnm", up));
            r3.add(new Key("⌫", null, DEL, 1.5f, true));
            rows.add(r3);
        } else {
            rows.add(chars("1234567890"));
            rows.add(chars("@#$%&-+()/"));
            List<Key> r3 = new ArrayList<>(chars("*\"':;!?=_"));
            r3.add(new Key("⌫", null, DEL, 1.5f, true));
            rows.add(r3);
        }

        List<Key> r4 = new ArrayList<>();
        r4.add(new Key(sym ? "ABC" : "?123", null, MODE, 1.5f, true));
        if (state != null && state.showSwitch()) r4.add(new Key("🌐", null, SWITCH, 1f, true));
        r4.add(new Key(",", ",", 0, 1f, false));
        r4.add(new Key("Oʻzbek · yangi", " ", SPACE, 4.5f, false));
        r4.add(new Key(".", ".", 0, 1f, false));
        r4.add(new Key(state != null ? state.enterLabel() : "⏎", null, ENTER, 1.6f, true));
        rows.add(r4);

        layoutKeys();
        invalidate();
    }

    private List<Key> letters(String s, boolean up) {
        List<Key> l = new ArrayList<>();
        for (char c : s.toCharArray()) {
            String t = String.valueOf(up ? Character.toUpperCase(c) : c);
            l.add(new Key(t, t, 0, 1f, false));
        }
        return l;
    }

    private List<Key> chars(String s) {
        List<Key> l = new ArrayList<>();
        for (char c : s.toCharArray()) l.add(new Key(String.valueOf(c), String.valueOf(c), 0, 1f, false));
        return l;
    }

    private float rowHeight(int i) { return (i == 0 ? 42 : 54) * dp; }

    @Override
    protected void onMeasure(int wSpec, int hSpec) {
        float h = 8 * dp;
        for (int i = 0; i < 5; i++) h += rowHeight(i);
        setMeasuredDimension(MeasureSpec.getSize(wSpec), (int) h);
    }

    @Override
    protected void onSizeChanged(int w, int h, int ow, int oh) {
        layoutKeys();
    }

    private void layoutKeys() {
        int w = getWidth();
        if (w == 0) return;
        float pad = 3 * dp, y = 4 * dp;
        for (int i = 0; i < rows.size(); i++) {
            List<Key> row = rows.get(i);
            float total = 0;
            for (Key k : row) total += k.weight;
            // 2-qator (asdf...) bitta tugma kam bo'lsa ham kenglik 10 ga teng bo'lsin
            float unit = (w - 2 * pad) / Math.max(total, i == 0 ? total : 10f);
            float x = pad + ((w - 2 * pad) - unit * total) / 2f;
            float rh = rowHeight(i);
            for (Key k : row) {
                k.rect.set(x + pad, y + pad, x + unit * k.weight - pad, y + rh - pad);
                x += unit * k.weight;
            }
            y += rh;
        }
    }

    @Override
    protected void onDraw(Canvas c) {
        float r = 7 * dp;
        for (int i = 0; i < rows.size(); i++) {
            for (Key k : rows.get(i)) {
                boolean pressed = isPressed(k);
                int color;
                if (pressed) color = KEY_PRESSED;
                else if (k.code == ENTER) color = ACCENT;
                else if (k.code == AUTO) color = state != null && state.auto() ? NEW : KEY_SPECIAL;
                else if (k.code == SHIFT && state != null && state.shift() > 0) color = KEY_PRESSED;
                else if (k.special || i == 0) color = KEY_SPECIAL;
                else color = KEY;
                keyPaint.setColor(color);
                c.drawRoundRect(k.rect, r, r, keyPaint);

                String label = k.label;
                Paint p = textPaint;
                float size = k.code == SPACE ? 13 : (label.length() > 2 ? 14 : (i == 0 ? 19 : 22));
                if (k.code == AUTO) {
                    p = smallPaint;
                    p.setColor(state != null && state.auto() ? GREEN : TEXT_DIM);
                    label = state != null && state.auto() ? "ch→ç ✓" : "ch→ç ✕";
                    size = 13;
                } else if (k.code == SPACE) {
                    p = smallPaint;
                    p.setColor(TEXT_DIM);
                }
                p.setTextSize(size * dp);
                float ty = k.rect.centerY() - (p.descent() + p.ascent()) / 2f;
                c.drawText(label, k.rect.centerX(), ty, p);
            }
        }
    }

    private boolean isPressed(Key k) {
        for (int i = 0; i < active.size(); i++) if (active.valueAt(i) == k) return true;
        return false;
    }

    private Key find(float x, float y) {
        Key best = null;
        float bestD = Float.MAX_VALUE;
        for (List<Key> row : rows)
            for (Key k : row) {
                if (k.rect.contains(x, y)) return k;
                // tugmalar orasidagi bo'shliqqa tegsa — eng yaqin tugma
                float dx = Math.max(Math.max(k.rect.left - x, 0), x - k.rect.right);
                float dy = Math.max(Math.max(k.rect.top - y, 0), y - k.rect.bottom);
                float d = dx * dx + dy * dy;
                if (d < bestD) { bestD = d; best = k; }
            }
        return bestD < (12 * dp) * (12 * dp) ? best : null;
    }

    private final Runnable repeat = new Runnable() {
        @Override public void run() {
            if (repeatKey == null) return;
            fire(repeatKey);
            handler.postDelayed(this, 45);
        }
    };

    private final Runnable longSpace = new Runnable() {
        @Override public void run() {
            longSpaceFired = true;
            if (listener != null) listener.onLongSpace();
        }
    };

    private void fire(Key k) {
        if (listener != null) listener.onKey(k);
    }

    @Override
    public boolean onTouchEvent(MotionEvent e) {
        int action = e.getActionMasked();
        int idx = e.getActionIndex();
        int id = e.getPointerId(idx);
        switch (action) {
            case MotionEvent.ACTION_DOWN:
            case MotionEvent.ACTION_POINTER_DOWN: {
                Key k = find(e.getX(idx), e.getY(idx));
                if (k == null) break;
                active.put(id, k);
                performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP);
                if (k.code == DEL) {
                    fire(k);
                    repeatKey = k;
                    handler.postDelayed(repeat, 400);
                } else if (k.code == SPACE) {
                    longSpaceFired = false;
                    handler.postDelayed(longSpace, 600);
                }
                invalidate();
                break;
            }
            case MotionEvent.ACTION_UP:
            case MotionEvent.ACTION_POINTER_UP: {
                Key k = active.get(id);
                active.remove(id);
                if (k != null) {
                    if (k.code == DEL) {
                        repeatKey = null;
                        handler.removeCallbacks(repeat);
                    } else if (k.code == SPACE) {
                        handler.removeCallbacks(longSpace);
                        if (!longSpaceFired) fire(k);
                    } else {
                        fire(k);
                    }
                }
                invalidate();
                break;
            }
            case MotionEvent.ACTION_CANCEL:
                active.clear();
                repeatKey = null;
                handler.removeCallbacks(repeat);
                handler.removeCallbacks(longSpace);
                invalidate();
                break;
        }
        return true;
    }
}
