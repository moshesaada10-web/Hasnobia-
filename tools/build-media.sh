#!/bin/bash
# Rebuild optimized media for the site from the source folders. Safe to re-run.
#   tools/build-media.sh            -> stills always, loops only when missing
#   FORCE=1 tools/build-media.sh    -> rebuild every loop too
set -u
SRC="$HOME/Documents/הסנוביה - סרטונים ועיצוב 12.26"
OUT="$(cd "$(dirname "$0")/.." && pwd)/media"
mkdir -p "$OUT/friends" "$OUT/loops" "$OUT/talk"

# key | Hebrew folder | still file
STILLS="gimi|גימי|דמות-ננו-בננה.png
ilush|אילוש|דמות-v3-gpt.png
yoad|יועד|דמות-ננו-בננה.png
atia|עטיה|דמות-v4.png
hershtik|הרשטיק|דמות-ננו-בננה.png
roza|רוזה|דמות-ננו-בננה.png
mantzur|מנצור|דמות-v2.png
pinto|פינטו|דמות-v1.png
gilad|גלעד|דמות-v1.png
hanoch|חנוך|דמות-v1.png
gershoni|גרשוני|דמות-v5-nano.png
saada|סעדה|דמות-v2.png"
# Loops whose source no longer matches the current still (a new loop is on the way).
SKIP_LOOPS=" ilush "

while IFS='|' read -r k h f; do
  cwebp -quiet -q 78 -resize 600 0 "$SRC/דוגמאות/$h/$f" -o "$OUT/friends/$k.webp"
  l="$SRC/לולאות/$k.mp4"
  case "$SKIP_LOOPS" in *" $k "*) continue;; esac
  if [ -s "$l" ] && { [ "${FORCE:-0}" = 1 ] || [ ! -s "$OUT/loops/$k.webp" ]; }; then
    ffmpeg -v error -y -i "$l" -an -vf "scale=540:-2,fps=24" -c:v libx264 -profile:v main -pix_fmt yuv420p -crf 27 -maxrate 1800k -bufsize 3600k -preset slow -movflags +faststart "$OUT/loops/$k.mp4"
    ffmpeg -v error -y -i "$OUT/loops/$k.mp4" -frames:v 1 -f image2pipe -vcodec png - | cwebp -quiet -q 74 -o "$OUT/loops/$k.webp" -- -
  fi
done <<< "$STILLS"

t() { # src key
  [ -s "$OUT/talk/$2.mp4" ] && return
  ffmpeg -v error -y -i "$1" -vf "scale=480:-2" -c:v libx264 -profile:v main -pix_fmt yuv420p -b:v 640k -maxrate 800k -bufsize 1600k -preset slow -c:a aac -b:a 64k -ac 1 -movflags +faststart "$OUT/talk/$2.mp4"
  ffmpeg -v error -y -ss 0.4 -i "$OUT/talk/$2.mp4" -frames:v 1 -q:v 4 "$OUT/talk/$2.jpg"
}
t "$SRC/דוגמאות/גימי/מדבר-v2.mp4" gimi
t "$SRC/דוגמאות/אילוש/מדבר-v1.mp4" ilush
ls -la "$OUT"/friends "$OUT"/loops
