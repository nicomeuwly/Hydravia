#!/bin/zsh
# Puts every capture of fr/ and en/ in its device frame (mockup.html), then
# converts it to the webp the site serves (public/shots/<lang>/).
# Needs Google Chrome and cwebp.   usage: ./build-mockups.sh
set -e
cd ${0:A:h}
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
for lang in fr en; do
  mkdir -p ../public/shots/$lang
  for shot in $lang/iphone-*.png $lang/watch-*.png; do
    name=${shot:t:r}
    if [[ $name == watch-* ]]; then device=watch size=567,891 width=567; else device=iphone size=1470,3000 width=900; fi
    "$chrome" --headless --disable-gpu --hide-scrollbars --allow-file-access-from-files \
      --default-background-color=00000000 --virtual-time-budget=2000 --window-size=$size \
      --screenshot="$PWD/$lang/mockup-$name.png" "file://$PWD/mockup.html?device=$device&src=$shot" >/dev/null 2>&1
    cwebp -quiet -q 86 -alpha_q 100 -resize $width 0 $lang/mockup-$name.png -o $lang/mockup-$name.webp
    cp $lang/mockup-$name.webp ../public/shots/$lang/
    echo "$lang/$name $(stat -f %z $lang/mockup-$name.webp)"
  done
done
