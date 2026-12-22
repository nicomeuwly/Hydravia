#!/bin/zsh
# Draws the share images (og.html) to public/og.jpg and public/og-en.jpg.
set -e
cd ${0:A:h}
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
tmp=$(mktemp -d)
for lang in fr en; do
  "$chrome" --headless --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --virtual-time-budget=2000 --window-size=1200,630 \
    --screenshot="$tmp/$lang.png" "file://$PWD/og.html?lang=$lang" >/dev/null 2>&1
done
sips -s format jpeg -s formatOptions 88 $tmp/fr.png --out ../public/og.jpg >/dev/null
sips -s format jpeg -s formatOptions 88 $tmp/en.png --out ../public/og-en.jpg >/dev/null
