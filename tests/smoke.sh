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
for n in Apple Banana; do $F -i "sine=300:d=10" -map_metadata -1 "$R/No Order Book/$n.mp3"; done
out=$(MODE=convert DRY_RUN=false ROOT_FOLDER=/tmp/books bash /scripts/m4brew.sh 2>&1)
rate=$(ffprobe -v error -select_streams a:0 -show_entries stream=sample_rate -of csv=p=0 "$R/M4B Book/M4B Book - Author.m4b")
if grep -q '"created":5,"skipped":0,"failed":1' <<<"$out" && [ "$rate" = 44100 ] && grep -q 'parts differ, re-encoding' <<<"$out"; then
  echo "PASS: 5 converted, 1 refused, M4B join kept $rate Hz"
else
  echo "$out"; echo "FAIL (M4B join: $rate Hz, expected 44100)"; exit 1
fi
