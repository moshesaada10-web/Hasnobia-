#!/bin/bash
# Rebuild optimized media for the redesign from the source folders. Safe to re-run (loops may arrive later).
set -u
SRC="$HOME/Documents/הסנוביה - סרטונים ועיצוב 12.26"
OUT="$(cd "$(dirname "$0")/.." && pwd)/media"
mkdir -p "$OUT/friends" "$OUT/loops" "$OUT/talk"
declare -a K=(gimi ilush yoad atia hershtik roza mantzur pinto gilad hanoch gershoni)
declare -a H=(גימי אילוש יועד עטיה הרשטיק רוזה מנצור פינטו גלעד חנוך גרשוני)
for i in "${!K[@]}"; do
  k=${K[$i]}; h=${H[$i]}; d="$SRC/דוגמאות/$h"
  f="$d/דמות-ננו-בננה.png"; [ "$k" = atia ] && f="$d/דמות-v4.png"; [ -f "$f" ] || f="$d/דמות-v1.png"
  [ -f "$OUT/friends/$k.webp" ] || cwebp -quiet -q 76 -resize 520 0 "$f" -o "$OUT/friends/$k.webp"
  l="$SRC/לולאות/$k.mp4"
  if [ -s "$l" ] && { [ "${FORCE:-0}" = 1 ] || [ ! -s "$OUT/loops/$k.webp" ]; }; then
    ffmpeg -v error -y -i "$l" -an -vf "scale=540:-2,fps=24" -c:v libx264 -profile:v main -pix_fmt yuv420p -crf 27 -maxrate 1800k -bufsize 3600k -preset slow -movflags +faststart "$OUT/loops/$k.mp4"
    ffmpeg -v error -y -i "$OUT/loops/$k.mp4" -frames:v 1 -f image2pipe -vcodec png - | cwebp -quiet -q 74 -o "$OUT/loops/$k.webp" -- -
  fi
done
t() { # src key
  [ -s "$OUT/talk/$2.mp4" ] && return
  ffmpeg -v error -y -i "$1" -vf "scale=480:-2" -c:v libx264 -profile:v main -pix_fmt yuv420p -b:v 640k -maxrate 800k -bufsize 1600k -preset slow -c:a aac -b:a 64k -ac 1 -movflags +faststart "$OUT/talk/$2.mp4"
  ffmpeg -v error -y -ss 0.4 -i "$OUT/talk/$2.mp4" -frames:v 1 -q:v 4 "$OUT/talk/$2.jpg"
}
t "$SRC/דוגמאות/גימי/מדבר-v2.mp4" gimi
t "$SRC/דוגמאות/אילוש/מדבר-v1.mp4" ilush
ls -la "$OUT"/friends "$OUT"/loops "$OUT"/talk
