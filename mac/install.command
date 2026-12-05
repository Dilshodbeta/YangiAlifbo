#!/bin/bash
# YangiAlifbo — macOS klaviaturasini o'rnatish (muallif: Juraqulov Dilshod)
DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/Library/Keyboard Layouts"
mkdir -p "$DEST"
cp "$DIR/YangiAlifbo.keylayout" "$DIR/YangiAlifbo.icns" "$DEST/" || { echo "Xato: fayllarni ko'chirib bo'lmadi"; exit 1; }
echo
echo "✅ O'rnatildi: $DEST"
echo
echo "Endi:"
echo "  1. Tizimdan chiqib qayta kiring (Apple menyusi → Chiqish) yoki Mac'ni qayta yoqing."
echo "  2. System Settings → Keyboard → Text Input → Edit… → «+» →"
echo "     Others (Boshqalar) → «Oʻzbek — Yangi alifbo» → Add."
echo "  3. Menyu satrida (yuqori o'ngda) yoki Ctrl+Probel / 🌐 bilan tanlang."
echo
open "x-apple.systempreferences:com.apple.Keyboard-Settings.extension" 2>/dev/null
read -n 1 -s -r -p "Yopish uchun istalgan tugmani bosing…"
