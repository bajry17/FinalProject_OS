#!/usr/bin/env bash
# Penggunaan: integrity-checker.sh -d DIR_ARSIP
set -uo pipefail

DIR=""
usage() { echo "Penggunaan: $0 -d DIR_ARSIP" >&2; }
while getopts ":d:" o; do
  case $o in d) DIR=$OPTARG ;; *) usage; exit 2 ;; esac
done
[[ -n $DIR ]] || { usage; exit 2; }
[[ -d $DIR ]] || { echo "ERROR: folder arsip tidak ditemukan: $DIR" >&2; exit 1; }

shopt -s nullglob
ARCH=("$DIR"/*.tar.gz)
(( ${#ARCH[@]} > 0 )) || { echo "ERROR: tidak ada arsip .tar.gz di $DIR" >&2; exit 1; }

LOG="$DIR/integrity.log"
bad=0
for a in "${ARCH[@]}"; do
  name=$(basename "$a")
  if   [[ ! -f "$a.sha256" ]]; then status="MISSING_CHECKSUM"
  elif ! ( cd "$DIR" && sha256sum -c --status "$name.sha256" ); then status="CORRUPTED"
  elif ! tar -tzf "$a" > /dev/null 2>&1; then status="UNREADABLE"
  else status="VALID"; fi
  [[ $status == VALID ]] || bad=$((bad+1))
  echo "$(date +%Y-%m-%dT%H:%M:%S) $name $status" | tee -a "$LOG"
done
echo "Ringkasan: ${#ARCH[@]} arsip diperiksa, $bad bermasalah"
(( bad == 0 )) || exit 1
