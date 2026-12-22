#!/bin/bash
# Fake books through the real script: 5 must convert, 1 must be refused,
# and matching M4B parts must be joined without re-encoding.
R=/tmp/books/Author; F="ffmpeg -nostdin -v error -y -f lavfi"
mkdir -p "$R"/{MP3,FLAC,M4A,M4B,Mixed,"No Order"}" Book"
for n in 1 2; do
  $F -i "sine=$((n*300)):d=10" "$R/MP3 Book/0$n.mp3"
  $F -i "sine=$((n*300)):d=10" "$R/FLAC Book/0$n.flac"
  $F -i "sine=$((n*300)):d=10" "$R/M4B Book/0$n.m4b"
  $F -i "sine=$((n*300)):d=10" -ar $((n*22050)) "$R/Mixed Book/0$n.m4b"
done
$F -i "sine=300:d=10" "$R/M4A Book/book.m4a"
# Put a cover inside one file of four of the books
$F -i "color=red:s=64x64" -frames:v 1 -update 1 /tmp/cover.png
for f in "MP3 Book/01.mp3" "FLAC Book/01.flac" "M4B Book/01.m4b" "M4A Book/book.m4a"; do
  ffmpeg -nostdin -v error -y -i "$R/$f" -i /tmp/cover.png -map 0:a -map 1 -c copy -disposition:v attached_pic "/tmp/c.${f##*.}"
  mv "/tmp/c.${f##*.}" "$R/$f"
done
for n in Apple Banana; do $F -i "sine=300:d=10" -map_metadata -1 "$R/No Order Book/$n.mp3"; done
out=$(MODE=convert DRY_RUN=false ROOT_FOLDER=/tmp/books bash /scripts/m4brew.sh 2>&1)
rate=$(ffprobe -v error -select_streams a:0 -show_entries stream=sample_rate -of csv=p=0 "$R/M4B Book/M4B Book - Author.m4b")
covers=$(for b in MP3 FLAC M4B M4A; do ffprobe -v error -select_streams v -show_entries stream=codec_name -of csv=p=0 "$R/$b Book/$b Book - Author.m4b"; done | grep -c png)
if grep -q '"created":5,"skipped":0,"failed":1' <<<"$out" && [ "$rate" = 44100 ] && [ "$covers" = 4 ] && grep -q 'parts differ, re-encoding' <<<"$out"; then
  echo "PASS: 5 converted, 1 refused, M4B join kept $rate Hz, 4 covers kept"
else
  echo "$out"; echo "FAIL (M4B join: $rate Hz, expected 44100; covers: $covers, expected 4)"; exit 1
fi
