#!/usr/bin/env python3
"""YangiAlifbo — macOS klaviatura tartibi generatori (muallif: Juraqulov Dilshod).

US (ABC) tartibiga asoslanadi; odatdagidek yozilgan harflar o'zi o'giriladi:
    ch -> ç   sh -> ş   o' -> ö   g' -> ğ   (katta harflar ham)
Mac klaviatura tartiblari "holat" (state) mexanizmiga ega: c, s, o, g bosilganda
harf darhol chiqmaydi, keyingi tugmani kutadi. Keyingi tugma h yoki ' bo'lsa —
yangi harf, bo'lmasa — kutilgan harf + yangi tugma chiqadi.
Qo'shimcha: Option+c/s/o/g -> ç ş ö ğ (Option+Shift -> katta).

Ishlatish:  python3 build_keylayout.py  ->  YangiAlifbo.keylayout
"""

NAME = "Oʻzbek — Yangi alifbo"
LAYOUT_ID = "-23417"  # maxsus tartiblar uchun manfiy raqam

# US ANSI: keycode -> (oddiy, Shift)
KEYS = {
    0: "aA", 1: "sS", 2: "dD", 3: "fF", 4: "hH", 5: "gG", 6: "zZ", 7: "xX", 8: "cC", 9: "vV",
    10: "§±", 11: "bB", 12: "qQ", 13: "wW", 14: "eE", 15: "rR", 16: "yY", 17: "tT",
    18: "1!", 19: "2@", 20: "3#", 21: "4$", 22: "6^", 23: "5%", 24: "=+", 25: "9(", 26: "7&",
    27: "-_", 28: "8*", 29: "0)", 30: "]}", 31: "oO", 32: "uU", 33: "[{", 34: "iI", 35: "pP",
    37: "lL", 38: "jJ", 39: "'\"", 40: "kK", 41: ";:", 42: "\\|", 43: ",<", 44: "/?", 45: "nN",
    46: "mM", 47: ".>", 49: "  ", 50: "`~",
    36: "\r\r", 48: "\t\t",
    # raqamli blok
    65: "..", 67: "**", 69: "++", 75: "//", 78: "--", 81: "==",
    82: "00", 83: "11", 84: "22", 85: "33", 86: "44", 87: "55", 88: "66", 89: "77", 91: "88", 92: "99",
}
# boshqaruv tugmalari: to'g'ridan-to'g'ri chiqadi (kutilgan harf avval chiqariladi)
CONTROL = {
    51: "\x08", 52: "\x03", 76: "\x03", 53: "\x1b", 71: "\x1b", 117: "\x7f",
    123: "\x1c", 124: "\x1d", 125: "\x1f", 126: "\x1e",
    115: "\x01", 119: "\x04", 116: "\x0b", 121: "\x0c", 114: "\x05",
}
for fk in (122, 120, 99, 118, 96, 97, 98, 100, 101, 109, 103, 111, 105, 107, 113, 106, 64, 79, 80, 90):
    CONTROL[fk] = "\x10"

OPTION = {"c": "ç", "s": "ş", "o": "ö", "g": "ğ"}
OPTION_SHIFT = {"c": "Ç", "s": "Ş", "o": "Ö", "g": "Ğ"}

# kutish holatlari: harf -> holat nomi
STATE = {"c": "lc", "C": "uc", "s": "ls", "S": "us", "o": "lo", "O": "uo", "g": "lg", "G": "ug"}
PENDING = {v: k for k, v in STATE.items()}
APOS = "'`"


def combo(pending, ch):
    """Kutilgan harf + yangi tugma birikmasi yangi harf bersa, uni qaytaradi."""
    p = pending.lower()
    up = pending.isupper()
    if p in "cs" and ch in "hH":
        return {"c": "çÇ", "s": "şŞ"}[p][up]
    if p in "og" and ch in APOS:
        return {"o": "öÖ", "g": "ğĞ"}[p][up]
    return None


def esc(s):
    out = []
    for c in s:
        if c.isalnum() and ord(c) < 128:
            out.append(c)
        else:
            out.append("&#x%04X;" % ord(c))
    return "".join(out)


def aid(ch):
    return "a%04X" % ord(ch)


def build():
    chars = set()
    for b, s in KEYS.values():
        chars.update((b, s))
    chars.update(OPTION.values(), OPTION_SHIFT.values())

    L = ['<?xml version="1.1" encoding="UTF-8"?>',
         '<!DOCTYPE keyboard SYSTEM "file://localhost/System/Library/DTDs/KeyboardLayout.dtd">',
         f'<!-- {NAME} — YangiAlifbo, muallif: Juraqulov Dilshod. build_keylayout.py yaratgan. -->',
         f'<keyboard group="126" id="{LAYOUT_ID}" name="{esc(NAME)}" maxout="2">',
         '  <layouts>',
         '    <layout first="0" last="255" mapSet="ansi" modifiers="mods"/>',
         '  </layouts>',
         '  <modifierMap id="mods" defaultIndex="0">',
         '    <keyMapSelect mapIndex="0"><modifier keys=""/></keyMapSelect>',
         '    <keyMapSelect mapIndex="1"><modifier keys="anyShift caps?"/></keyMapSelect>',
         '    <keyMapSelect mapIndex="2"><modifier keys="caps"/></keyMapSelect>',
         '    <keyMapSelect mapIndex="3"><modifier keys="anyOption caps?"/></keyMapSelect>',
         '    <keyMapSelect mapIndex="4"><modifier keys="anyShift anyOption caps?"/></keyMapSelect>',
         '    <keyMapSelect mapIndex="5"><modifier keys="command anyShift? anyOption? caps? anyControl?"/></keyMapSelect>',
         '    <keyMapSelect mapIndex="6"><modifier keys="anyControl anyShift? anyOption? caps?"/></keyMapSelect>',
         '  </modifierMap>',
         '  <keyMapSet id="ansi">']

    def keymap(idx, pick):
        L.append(f'    <keyMap index="{idx}">')
        for code in sorted(set(KEYS) | set(CONTROL)):
            if code in CONTROL:
                L.append(f'      <key code="{code}" output="{esc(CONTROL[code])}"/>')
                continue
            kind, val = pick(code, KEYS[code])
            if kind == "a":
                L.append(f'      <key code="{code}" action="{aid(val)}"/>')
            else:
                L.append(f'      <key code="{code}" output="{esc(val)}"/>')
        L.append('    </keyMap>')

    keymap(0, lambda c, k: ("a", k[0]))
    keymap(1, lambda c, k: ("a", k[1]))
    keymap(2, lambda c, k: ("a", k[1] if k[0].isalpha() else k[0]))
    keymap(3, lambda c, k: ("a", OPTION.get(k[0], k[0])))
    keymap(4, lambda c, k: ("a", OPTION_SHIFT.get(k[0], k[1])))
    # Command: tezkor tugmalar (Cmd+C, Cmd+S...) uchun oddiy harflar
    keymap(5, lambda c, k: ("o", k[0]))
    # Control: Ctrl+A..Z -> boshqaruv belgilari (terminal uchun)
    keymap(6, lambda c, k: ("o", chr(ord(k[0]) - 96) if "a" <= k[0] <= "z" else k[0]))
    L.append('  </keyMapSet>')

    L.append('  <actions>')
    for ch in sorted(chars):
        L.append(f'    <action id="{aid(ch)}">')
        if ch in STATE:
            L.append(f'      <when state="none" next="{STATE[ch]}"/>')
        else:
            L.append(f'      <when state="none" output="{esc(ch)}"/>')
        for st, p in PENDING.items():
            new = combo(p, ch)
            if new:
                L.append(f'      <when state="{st}" output="{esc(new)}"/>')
            elif ch in STATE:
                L.append(f'      <when state="{st}" output="{esc(p)}" next="{STATE[ch]}"/>')
            else:
                L.append(f'      <when state="{st}" output="{esc(p + ch)}"/>')
        L.append('    </action>')
    L.append('  </actions>')

    L.append('  <terminators>')
    for st, p in PENDING.items():
        L.append(f'    <when state="{st}" output="{esc(p)}"/>')
    L.append('  </terminators>')
    L.append('</keyboard>')
    return "\n".join(L) + "\n"


# ---- o'z-o'zini tekshirish: tartibni simulyatsiya qilish ----
def simulate(text):
    state, out = "none", []
    for ch in text:
        if state != "none":
            p = PENDING[state]
            new = combo(p, ch)
            if new:
                out.append(new); state = "none"; continue
            out.append(p); state = "none"
        if ch in STATE:
            state = STATE[ch]
        else:
            out.append(ch)
    if state != "none":
        out.append(PENDING[state])
    return "".join(out)


if __name__ == "__main__":
    import os
    tests = {
        "Toshkent shahri chiroyli": "Toşkent şahri çiroyli",
        "so'z go'sht o'g'il to'g'ri": "söz göşt öğil töğri",
        "O'ZBEKISTON CHOY SHAHAR G'ALLA": "ÖZBEKISTON ÇOY ŞAHAR ĞALLA",
        "ma'no a'zo mashhur ccoo": "ma'no a'zo maşhur ccoo",
        "Cho'l, Sho'rva; tog'": "Çöl, Şörva; toğ",
    }
    for src, want in tests.items():
        got = simulate(src)
        assert got == want, (src, got, want)
    xml = build()
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "YangiAlifbo.keylayout")
    with open(path, "w", encoding="utf-8") as f:
        f.write(xml)
    print("OK:", path, len(xml), "bayt")
