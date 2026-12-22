#!/bin/bash
# Fake books through the real script: 4 must convert, 1 must be refused.
R=/tmp/books/Author; F="ffmpeg -nostdin -v error -y -f lavfi"
mkdir -p "$R"/{MP3,FLAC,M4A,M4B,"No Order"}" Book"
for n in 1 2; do
  $F -i "sine=$((n*300)):d=10" "$R/MP3 Book/0$n.mp3"
  $F -i "sine=$((n*300)):d=10" "$R/FLAC Book/0$n.flac"
  $F -i "sine=$((n*300)):d=10" "$R/M4B Book/0$n.m4b"
done
$F -i "sine=300:d=10" "$R/M4A Book/book.m4a"
for n in Apple Banana; do $F -i "sine=300:d=10" -map_metadata -1 "$R/No Order Book/$n.mp3"; done
out=$(MODE=convert DRY_RUN=false ROOT_FOLDER=/tmp/books bash /scripts/m4brew.sh 2>&1)
if grep -q '"created":4,"skipped":0,"failed":1' <<<"$out"; then echo "PASS: 4 converted, 1 refused"; else echo "$out"; echo "FAIL"; exit 1; fi
