#!/usr/bin/env bash
# Penggunaan: log-archiver.sh -i DIR_INPUT -o DIR_ARSIP
set -euo pipefail

IN=""; OUT=""
usage() { echo "Penggunaan: $0 -i DIR_INPUT -o DIR_ARSIP" >&2; }
while getopts ":i:o:" opt; do
  case $opt in i) IN=$OPTARG ;; o) OUT=$OPTARG ;; *) usage; exit 2 ;; esac
done
[[ -n $IN && -n $OUT ]] || { usage; exit 2; }
[[ -d $IN ]] || { echo "ERROR: folder input tidak ditemukan: $IN" >&2; exit 1; }
[[ -n "$(find "$IN" -type f -print -quit)" ]] || { echo "ERROR: folder input kosong: $IN" >&2; exit 1; }

mkdir -p "$OUT"
NAME="logs-$(date +%Y%m%d-%H%M%S).tar.gz"
[[ ! -e "$OUT/$NAME" ]] || { echo "ERROR: arsip $NAME sudah ada" >&2; exit 1; }
TMP="$OUT/.$NAME.tmp"
trap 'rm -f "$TMP"' EXIT

# pipeline.log dikecualikan karena masih ditulis proses lain saat arsip dibuat
tar --exclude='pipeline.log' -czf "$TMP" -C "$IN" .
tar -tzf "$TMP" > /dev/null
mv "$TMP" "$OUT/$NAME"
( cd "$OUT" && sha256sum "$NAME" > "$NAME.sha256" )

echo "Arsip dibuat : $OUT/$NAME"
echo "Checksum     : $OUT/$NAME.sha256"
