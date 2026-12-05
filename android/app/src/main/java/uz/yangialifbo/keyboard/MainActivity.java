package uz.yangialifbo.keyboard;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.provider.Settings;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.view.inputmethod.InputMethodInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

/**
 * Sozlash oynasi: klaviaturani yoqish, tanlash va sinab ko'rish.
 * Muallif: Juraqulov Dilshod
 */
public class MainActivity extends Activity {

    private TextView status;
    private Button step1, step2;
    private float dp;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        dp = getResources().getDisplayMetrics().density;

        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        int p = (int) (20 * dp);
        root.setPadding(p, (int) (32 * dp), p, p);
        root.setBackgroundColor(0xFFF4F6FB);

        TextView logo = new TextView(this);
        logo.setText("Ö");
        logo.setTextColor(0xFFFFFFFF);
        logo.setTextSize(30);
        logo.setTypeface(Typeface.DEFAULT_BOLD);
        logo.setGravity(Gravity.CENTER);
        GradientDrawable g = new GradientDrawable();
        g.setColor(0xFF4F46E5);
        g.setCornerRadius(14 * dp);
        logo.setBackground(g);
        root.addView(logo, new LinearLayout.LayoutParams((int) (56 * dp), (int) (56 * dp)));

        root.addView(text("Oʻzbek — Yangi alifbo", 24, true, 0xFF142033, 14));
        root.addView(text("Odatdagidek yozing — harflar o‘zi almashadi:\n"
                + "ch → ç    sh → ş    o' → ö    g' → ğ", 16, false, 0xFF142033, 8));
        root.addView(text("Inglizcha «ch» kerak bo‘lsa — ç chiqqach darhol ⌫ bosing, «ch» qaytadi. "
                + "Yuqoridagi «ch→ç» tugmasi almashtirishni yoqadi/o‘chiradi. "
                + "Probelni bosib turing — boshqa klaviaturaga o‘tish.", 14, false, 0xFF667389, 8));

        step1 = button("1. Klaviaturani yoqish", v ->
                startActivity(new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)));
        root.addView(step1, lp(20));
        step2 = button("2. Klaviaturani tanlash", v -> {
            InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
            if (imm != null) imm.showInputMethodPicker();
        });
        root.addView(step2, lp(10));

        status = text("", 14, true, 0xFF12803C, 12);
        root.addView(status);

        root.addView(text("3. Sinab ko‘ring:", 16, true, 0xFF142033, 18));
        EditText test = new EditText(this);
        test.setHint("choy, shahar, o'g'il …");
        test.setMinLines(3);
        test.setGravity(Gravity.TOP);
        test.setTextSize(18);
        root.addView(test, lp(6));
        TextView preview = text("", 14, false, 0xFF667389, 6);
        root.addView(preview);
        test.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int a, int c, int d) {}
            @Override public void afterTextChanged(Editable s) {
                preview.setText(s.length() == 0 ? "" : "Boshqa klaviaturada yozilgan matnni ham o‘girib ko‘rsatadi:\n" + Alifbo.convert(s));
            }
        });

        root.addView(text("Klaviatura internetga ulanmaydi va yozganlaringizni hech qayerga yubormaydi.\n"
                + "Muallif: Juraqulov Dilshod · github.com/Dilshodbeta/YangiAlifbo", 12, false, 0xFF667389, 24));

        ScrollView sv = new ScrollView(this);
        sv.setFillViewport(true);
        sv.addView(root);
        setContentView(sv);
    }

    @Override
    protected void onResume() {
        super.onResume();
        refresh();
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) refresh(); // tanlash oynasi yopilgandan keyin
    }

    private void refresh() {
        boolean enabled = false;
        InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
        if (imm != null) {
            for (InputMethodInfo i : imm.getEnabledInputMethodList())
                if (i.getPackageName().equals(getPackageName())) enabled = true;
        }
        String cur = Settings.Secure.getString(getContentResolver(), Settings.Secure.DEFAULT_INPUT_METHOD);
        boolean selected = cur != null && cur.startsWith(getPackageName() + "/");
        step1.setEnabled(!enabled);
        step1.setText(enabled ? "1. Yoqilgan ✓" : "1. Klaviaturani yoqish");
        step2.setText(selected ? "2. Tanlangan ✓" : "2. Klaviaturani tanlash");
        status.setText(selected ? "Tayyor! Endi istalgan ilovada yangi alifboda yozasiz."
                : enabled ? "Endi 2-tugmani bosib, «Oʻzbek — Yangi alifbo» ni tanlang."
                : "Avval 1-tugmani bosib, ro‘yxatda «Oʻzbek — Yangi alifbo» ni yoqing.");
    }

    private TextView text(String s, int sp, boolean bold, int color, int topDp) {
        TextView t = new TextView(this);
        t.setText(s);
        t.setTextSize(sp);
        t.setTextColor(color);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        t.setLineSpacing(0, 1.2f);
        t.setLayoutParams(lp(topDp));
        return t;
    }

    private Button button(String s, View.OnClickListener l) {
        Button btn = new Button(this);
        btn.setText(s);
        btn.setAllCaps(false);
        btn.setTextSize(16);
        btn.setOnClickListener(l);
        return btn;
    }

    private LinearLayout.LayoutParams lp(int topDp) {
        LinearLayout.LayoutParams l = new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT);
        l.topMargin = (int) (topDp * dp);
        return l;
    }
}
