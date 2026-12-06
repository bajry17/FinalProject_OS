#!/usr/bin/env bash
# generator -> collector -> archiver -> integrity checker. Berhenti di step pertama yang gagal.
set -uo pipefail

S=/app/scripts
GEN_OUT="${GEN_OUT:-/data/sample-logs}"
COLLECT_SRC="${COLLECT_SRC:-/data/sample-logs}"
PROCESSED=/data/processed
ARCHIVES=/data/archives
LOG="$PROCESSED/pipeline.log"
mkdir -p "$PROCESSED" "$ARCHIVES"

note() { echo "$(date +%Y-%m-%dT%H:%M:%S) $*" | tee -a "$LOG"; }

run_step() {
  local name="$1"; shift
  note "START $name"
  if "$@" 2>&1 | tee -a "$LOG"; then
    note "OK    $name"
  else
    note "GAGAL $name -- pipeline dihentikan"
    exit 1
  fi
}

run_step generator  bash "$S/log-generator.sh" "$GEN_OUT" 40
run_step collector  bash "$S/log-collector.sh" -s "$COLLECT_SRC" -o "$PROCESSED"
run_step archiver   bash "$S/log-archiver.sh" -i "$PROCESSED" -o "$ARCHIVES"
run_step integrity  bash "$S/integrity-checker.sh" -d "$ARCHIVES"

LATEST=$(ls -1t "$ARCHIVES"/*.tar.gz | head -n1)
note "PIPELINE SUKSES"
note "summary   : $PROCESSED/summary.txt"
note "arsip     : $LATEST"
note "checksum  : $LATEST.sha256"
note "integritas: $ARCHIVES/integrity.log"
