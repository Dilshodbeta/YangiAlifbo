package uz.yangialifbo.keyboard;

import android.content.Context;
import android.content.SharedPreferences;
import android.inputmethodservice.InputMethodService;
import android.os.Build;
import android.os.SystemClock;
import android.text.InputType;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;
import android.view.inputmethod.InputMethodManager;

/**
 * «Oʻzbek — Yangi alifbo» klaviaturasi.
 * Odatdagidek yozasiz: c+h → ç, s+h → ş, o+' → ö, g+' → ğ.
 * Almashtirishdan keyin darhol ⌫ bosilsa — asl ikki harf qaytadi (masalan, inglizcha "ch" uchun).
 * Internetga ulanmaydi, matnni hech qayerga yubormaydi.
 * Muallif: Juraqulov Dilshod
 */
public class YangiIME extends InputMethodService implements KeyboardView.Listener, KeyboardView.State {

    private KeyboardView view;
    private SharedPreferences prefs;
    private int shift;              // 0, 1 (bir martalik), 2 (Caps Lock)
    private long lastShiftTap;
    private boolean symbols;
    private boolean auto = true;
    private String undoText;        // oxirgi almashtirishdan oldingi harf(lar)
    private int undoLen = 1;        // almashtirish natijasining uzunligi

    @Override
    public void onCreate() {
        super.onCreate();
        prefs = getSharedPreferences("yangi", Context.MODE_PRIVATE);
        auto = prefs.getBoolean("auto", true);
    }

    @Override
    public View onCreateInputView() {
        view = new KeyboardView(this);
        view.setListener(this);
        view.setState(this);
        return view;
    }

    @Override
    public void onStartInputView(EditorInfo info, boolean restarting) {
        super.onStartInputView(info, restarting);
        int cls = info.inputType & InputType.TYPE_MASK_CLASS;
        symbols = cls == InputType.TYPE_CLASS_NUMBER || cls == InputType.TYPE_CLASS_PHONE
                || cls == InputType.TYPE_CLASS_DATETIME;
        shift = 0;
        undoText = null;
        updateAutoShift();
        if (view != null) view.rebuild();
    }

    // ---------- KeyboardView.State ----------
    @Override public int shift() { return shift; }
    @Override public boolean auto() { return auto; }
    @Override public boolean symbols() { return symbols; }

    @Override
    public boolean showSwitch() {
        if (Build.VERSION.SDK_INT >= 28) return shouldOfferSwitchingToNextInputMethod();
        return true;
    }

    @Override
    public String enterLabel() {
        EditorInfo ei = getCurrentInputEditorInfo();
        if (ei == null || (ei.imeOptions & EditorInfo.IME_FLAG_NO_ENTER_ACTION) != 0) return "⏎";
        switch (ei.imeOptions & EditorInfo.IME_MASK_ACTION) {
            case EditorInfo.IME_ACTION_SEARCH: return "🔍";
            case EditorInfo.IME_ACTION_SEND: return "➤";
            case EditorInfo.IME_ACTION_GO:
            case EditorInfo.IME_ACTION_NEXT: return "→";
            case EditorInfo.IME_ACTION_DONE: return "✓";
            default: return "⏎";
        }
    }

    // ---------- tugmalar ----------
    @Override
    public void onKey(KeyboardView.Key key) {
        InputConnection ic = getCurrentInputConnection();
        if (ic == null) return;
        switch (key.code) {
            case KeyboardView.SHIFT: {
                long now = SystemClock.uptimeMillis();
                if (shift == 0) shift = (now - lastShiftTap < 350) ? 2 : 1;
                else if (shift == 1 && now - lastShiftTap < 350) shift = 2;
                else shift = 0;
                lastShiftTap = now;
                view.rebuild();
                return;
            }
            case KeyboardView.MODE:
                symbols = !symbols;
                view.rebuild();
                return;
            case KeyboardView.AUTO:
                auto = !auto;
                prefs.edit().putBoolean("auto", auto).apply();
                undoText = null;
                view.invalidate();
                return;
            case KeyboardView.SWITCH:
                switchKeyboard();
                return;
            case KeyboardView.DEL:
                onDelete(ic);
                return;
            case KeyboardView.ENTER:
                undoText = null;
                onEnter(ic);
                updateAutoShift();
                return;
        }
        if (key.text != null) typeText(ic, key.text);
    }

    @Override
    public void onLongSpace() {
        InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
        if (imm != null) imm.showInputMethodPicker();
    }

    private void typeText(InputConnection ic, String text) {
        undoText = null;
        if (auto && text.length() == 1) {
            char cur = text.charAt(0);
            CharSequence before = ic.getTextBeforeCursor(1, 0);
            CharSequence selected = ic.getSelectedText(0);
            boolean noSelection = selected == null || selected.length() == 0;
            if (noSelection) {
                char prev = before != null && before.length() == 1 ? before.charAt(0) : 0;
                int target = AutoService.target(prefs);
                Alifbo.Step s = Alifbo.step(prev, cur, target);
                if (s != null) {
                    ic.beginBatchEdit();
                    if (s.del && prev != 0) ic.deleteSurroundingText(1, 0);
                    ic.commitText(s.ins, 1);
                    ic.endBatchEdit();
                    // ⌫ bilan bekor qilish faqat ikki harf birlashganda (ch → ç); kirill rejimida oddiy ⌫
                    undoText = s.del && prev != 0 && target != Alifbo.KIRILL ? "" + prev + cur : null;
                    undoLen = s.ins.length();
                    afterChar();
                    return;
                }
            }
        }
        ic.commitText(text, 1);
        afterChar();
    }

    private void afterChar() {
        if (shift == 1) {
            shift = 0;
            view.rebuild();
        }
        updateAutoShift();
    }

    private void onDelete(InputConnection ic) {
        if (undoText != null) {
            // almashtirishni bekor qilish: ç → ch
            ic.beginBatchEdit();
            ic.deleteSurroundingText(undoLen, 0);
            ic.commitText(undoText, 1);
            ic.endBatchEdit();
            undoText = null;
            return;
        }
        CharSequence sel = ic.getSelectedText(0);
        if (sel != null && sel.length() > 0) ic.commitText("", 1);
        else sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL);
        updateAutoShift();
    }

    private void onEnter(InputConnection ic) {
        EditorInfo ei = getCurrentInputEditorInfo();
        int action = ei == null ? EditorInfo.IME_ACTION_NONE : ei.imeOptions & EditorInfo.IME_MASK_ACTION;
        boolean multiLine = ei != null && (ei.inputType & InputType.TYPE_TEXT_FLAG_MULTI_LINE) != 0;
        boolean noAction = ei == null || (ei.imeOptions & EditorInfo.IME_FLAG_NO_ENTER_ACTION) != 0;
        if (!multiLine && !noAction && action != EditorInfo.IME_ACTION_NONE && action != EditorInfo.IME_ACTION_UNSPECIFIED) {
            ic.performEditorAction(action);
        } else {
            sendKeyChar('\n');
        }
    }

    private void switchKeyboard() {
        if (Build.VERSION.SDK_INT >= 28) {
            if (!switchToNextInputMethod(false)) onLongSpace();
        } else {
            onLongSpace();
        }
    }

    /** Gap boshida avtomatik katta harf. */
    private void updateAutoShift() {
        if (view == null || shift == 2 || symbols) return;
        EditorInfo ei = getCurrentInputEditorInfo();
        InputConnection ic = getCurrentInputConnection();
        if (ei == null || ic == null) return;
        int caps = ei.inputType != InputType.TYPE_NULL ? ic.getCursorCapsMode(ei.inputType) : 0;
        int want = caps != 0 ? 1 : 0;
        if (want != shift) {
            shift = want;
            view.rebuild();
        }
    }
}
