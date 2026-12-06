#!/usr/bin/env bash
# Dijalankan dari WSL host. Exit 0 hanya jika container berjalan dan limit terpasang.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
CT="${CONTAINER_NAME:-sysguard-logtools}"
mkdir -p evidence
OUT="evidence/monitor-$(date +%Y%m%d-%H%M%S).txt"

main() {
  echo "=== Monitor $CT @ $(date -Is) ==="
  local status mem cpu
  if ! status=$(docker inspect -f '{{.State.Status}}' "$CT" 2>/dev/null); then
    echo "GAGAL: container $CT tidak ditemukan"; return 1
  fi
  echo "Status : $status"
  if [[ "$status" != "running" ]]; then
    echo "GAGAL: container tidak berjalan (status: $status)"; return 1
  fi
  mem=$(docker inspect -f '{{.HostConfig.Memory}}' "$CT")
  cpu=$(docker inspect -f '{{.HostConfig.NanoCpus}}' "$CT")
  echo "Limit  : Memory=$mem NanoCpus=$cpu"
  if [[ "$mem" == "0" || "$cpu" == "0" ]]; then
    echo "GAGAL: resource limit belum diterapkan"; return 1
  fi
  echo "--- docker stats ---"
  docker stats --no-stream "$CT" || return 1
  echo "--- docker logs (20 baris terakhir) ---"
  docker logs --tail 20 "$CT" 2>&1
  echo "STATUS: OK"
}
main 2>&1 | tee "$OUT"
exit "${PIPESTATUS[0]}"
