package uz.yangialifbo.keyboard;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Gravity;
import android.view.View;
import android.view.inputmethod.InputMethodInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.RadioButton;
import android.widget.RadioGroup;
import android.widget.ScrollView;
import android.widget.TextView;

/**
 * Sozlash oynasi.
 *  A) Avtomatik rejim — odatiy klaviatura bilan, butun telefonda (tavsiya etiladi).
 *  B) O'z klaviaturamiz — «Oʻzbek — Yangi alifbo».
 * Muallif: Juraqulov Dilshod
 */
public class MainActivity extends Activity {

    private float dp;
    private SharedPreferences prefs;
    private TextView autoStatus, imeStatus;
    private Button autoBtn, step1, step2;
    private CheckBox autoOn;

    @Override
    protected void onCreate(Bundle b) {
        super.onCreate(b);
        dp = getResources().getDisplayMetrics().density;
        prefs = getSharedPreferences(AutoService.PREFS, Context.MODE_PRIVATE);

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
        logo.setBackground(round(0xFF4F46E5, 14));
        root.addView(logo, new LinearLayout.LayoutParams((int) (56 * dp), (int) (56 * dp)));

        root.addView(text("Yangi alifbo", 26, true, 0xFF142033, 14));
        root.addView(text("Odatdagidek yozing — harflar o‘zi almashadi:\nch → ç    sh → ş    o' → ö    g' → ğ",
                16, false, 0xFF142033, 6));

        // ---------- A) Avtomatik rejim ----------
        LinearLayout a = card(root, "Avtomatik — har qanday klaviatura bilan (tavsiya)");
        a.addView(text("O‘zingizning odatiy klaviaturangiz (Gboard, Samsung…) qoladi. "
                + "Telegram, WhatsApp, SMS — barcha ilovalarda yozilgan ch, sh, o', g' o‘zi almashadi.",
                14, false, 0xFF4A5568, 4));
        autoBtn = button("Avtomatik rejimni yoqish", v ->
                startActivity(new Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)));
        a.addView(autoBtn, lp(12));
        a.addView(text("«O‘rnatilgan ilovalar» ro‘yxatidan «Yangi alifbo — avtomatik» ni toping va yoqing.",
                13, false, 0xFF667389, 6));
        if (Build.VERSION.SDK_INT >= 33) {
            a.addView(text("Yoqib bo‘lmasa (Android 13+ «cheklangan sozlama» desa): pastdagi tugma → "
                    + "o‘ng yuqoridagi ⋮ → «Cheklangan sozlamalarga ruxsat berish», so‘ng qayta urinib ko‘ring.",
                    13, false, 0xFFB45309, 6));
            a.addView(button("Ilova ma’lumotlarini ochish", v -> startActivity(
                    new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + getPackageName())))),
                    lp(6));
        }
        autoStatus = text("", 14, true, 0xFF12803C, 10);
        a.addView(autoStatus);

        autoOn = check("Almashtirish yoqilgan", AutoService.KEY_ON, true);
        a.addView(autoOn, lp(8));

        // yo'nalish
        a.addView(text("Natija qaysi yozuvda chiqsin:", 15, true, 0xFF142033, 12));
        RadioGroup rg = new RadioGroup(this);
        RadioButton toNew = radio("Yangi alifbo (ç ş ö ğ)", 1);
        RadioButton toKir = radio("Kirill (ш ч ў ғ)", 2);
        rg.addView(toNew);
        rg.addView(toKir);
        a.addView(rg, lp(2));
        CheckBox kirIn = check("Kirill harflarda yozilganini ham yangi alifboga o‘girish (шаҳар → şahar)",
                AutoService.KEY_KIRILL_IN, true);
        a.addView(kirIn, lp(2));
        TextView dirHint = text("", 13, false, 0xFF667389, 2);
        a.addView(dirHint);
        Runnable syncDir = () -> {
            boolean kir = prefs.getInt(AutoService.KEY_TARGET, 0) == Alifbo.KIRILL;
            rg.check(kir ? 2 : 1);
            kirIn.setEnabled(!kir);
            dirHint.setText(kir
                    ? "Lotin harflarida yozasiz: shahar, choy, o'g'il → шаҳар, чой, ўғил."
                    : "Lotinda: choy, o'g'il → çoy, öğil. Kirillda (yoqilgan bo‘lsa): чой, ўғил → çoy, öğil.");
        };
        syncDir.run();
        rg.setOnCheckedChangeListener((g, id) -> {
            prefs.edit().putInt(AutoService.KEY_TARGET, id == 2 ? Alifbo.KIRILL : Alifbo.YANGI).apply();
            syncDir.run();
        });
        a.addView(text("Tezkor o‘chirish: bildirishnomalar pardasiga «Yangi alifbo» tugmasini qo‘shing "
                + "(pardani tortib ✏️ «Tahrirlash»).", 13, false, 0xFF667389, 2));
        a.addView(check("Faqat o‘zbek tilidagi klaviaturada", AutoService.KEY_UZ_ONLY, false), lp(8));
        a.addView(text("Gboard’ga o‘zbek tilini qo‘shsangiz: 🌐 bilan o‘zbekchaga o‘tganda — yangi alifbo, "
                + "inglizcha/ruschada — oddiy yozish.", 13, false, 0xFF667389, 2));

        // ---------- B) O'z klaviaturamiz ----------
        LinearLayout k = card(root, "Yoki: «Oʻzbek — Yangi alifbo» klaviaturasi");
        k.addView(text("Yuqorida ö ğ ş ç tugmalari bor; ç chiqqach darhol ⌫ — «ch» qaytadi. "
                + "Probelni bosib turing — boshqa klaviaturaga o‘tish.", 14, false, 0xFF4A5568, 4));
        step1 = button("1. Klaviaturani yoqish", v ->
                startActivity(new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)));
        k.addView(step1, lp(12));
        step2 = button("2. Klaviaturani tanlash", v -> {
            InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
            if (imm != null) imm.showInputMethodPicker();
        });
        k.addView(step2, lp(6));
        imeStatus = text("", 14, true, 0xFF12803C, 8);
        k.addView(imeStatus);

        // ---------- sinash ----------
        root.addView(text("Sinab ko‘ring:", 16, true, 0xFF142033, 22));
        EditText test = new EditText(this);
        test.setHint("choy, shahar, o'g'il … yoki чой, шаҳар");
        test.setMinLines(3);
        test.setGravity(Gravity.TOP);
        test.setTextSize(18);
        root.addView(test, lp(6));
        TextView preview = text("", 14, false, 0xFF667389, 6);
        root.addView(preview);
        test.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int st, int c, int d) {}
            @Override public void onTextChanged(CharSequence s, int st, int c, int d) {}
            @Override public void afterTextChanged(Editable s) {
                String conv = Alifbo.convert(s, AutoService.target(prefs), (char) 0);
                preview.setText(conv.contentEquals(s) ? "" : "Natija: " + conv);
            }
        });

        root.addView(text("Ilovada internet ruxsati yo‘q — yozganlaringiz telefondan chiqmaydi.\n"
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
        if (hasFocus) refresh();
    }

    private void refresh() {
        // avtomatik rejim
        String list = Settings.Secure.getString(getContentResolver(), Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES);
        boolean svc = list != null && list.contains(getPackageName() + "/");
        autoBtn.setText(svc ? "Avtomatik rejim yoqilgan ✓" : "Avtomatik rejimni yoqish");
        autoOn.setChecked(prefs.getBoolean(AutoService.KEY_ON, true));
        autoStatus.setText(svc ? "Tayyor! Odatiy klaviaturangizda yozavering." : "Hali yoqilmagan.");
        autoStatus.setTextColor(svc ? 0xFF12803C : 0xFFB45309);

        // o'z klaviaturamiz
        boolean enabled = false;
        InputMethodManager imm = (InputMethodManager) getSystemService(INPUT_METHOD_SERVICE);
        if (imm != null)
            for (InputMethodInfo i : imm.getEnabledInputMethodList())
                if (i.getPackageName().equals(getPackageName())) enabled = true;
        String cur = Settings.Secure.getString(getContentResolver(), Settings.Secure.DEFAULT_INPUT_METHOD);
        boolean selected = cur != null && cur.startsWith(getPackageName() + "/");
        step1.setText(enabled ? "1. Yoqilgan ✓" : "1. Klaviaturani yoqish");
        step2.setText(selected ? "2. Tanlangan ✓" : "2. Klaviaturani tanlash");
        imeStatus.setText(selected ? "«Oʻzbek — Yangi alifbo» klaviaturasi tanlangan." : "");
    }

    // ---------- yordamchilar ----------
    private LinearLayout card(LinearLayout root, String title) {
        LinearLayout c = new LinearLayout(this);
        c.setOrientation(LinearLayout.VERTICAL);
        int p = (int) (16 * dp);
        c.setPadding(p, p, p, p);
        c.setBackground(round(0xFFFFFFFF, 16));
        root.addView(c, lp(18));
        c.addView(text(title, 17, true, 0xFF142033, 0));
        return c;
    }

    private GradientDrawable round(int color, int radiusDp) {
        GradientDrawable g = new GradientDrawable();
        g.setColor(color);
        g.setCornerRadius(radiusDp * dp);
        return g;
    }

    private CheckBox check(String label, String key, boolean def) {
        CheckBox c = new CheckBox(this);
        c.setText(label);
        c.setTextSize(15);
        c.setChecked(prefs.getBoolean(key, def));
        c.setOnCheckedChangeListener((v, on) -> prefs.edit().putBoolean(key, on).apply());
        return c;
    }

    private RadioButton radio(String label, int id) {
        RadioButton r = new RadioButton(this);
        r.setText(label);
        r.setTextSize(15);
        r.setId(id);
        return r;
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
