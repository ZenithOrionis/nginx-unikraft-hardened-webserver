#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

TARGET_URL="${1:-$(project_url "${HOST_PORT}")}"
CONNECTIONS="${CONNECTIONS:-100}"
DURATION="${DURATION:-30s}"
REQUESTS="${REQUESTS:-5000}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
TARGET_ID="$(printf '%s' "${TARGET_URL}" | sed -E 's#^[A-Za-z]+://##; s#[^A-Za-z0-9._-]#_#g')"
OUT_DIR="${PROJECT_ROOT}/benchmarks"
mkdir -p "${OUT_DIR}"

info "Benchmark target: ${TARGET_URL}"

if command -v wrk >/dev/null 2>&1; then
  OUT_FILE="${OUT_DIR}/wrk-${TARGET_ID}-${TIMESTAMP}.txt"
  info "Running wrk: duration=${DURATION}, connections=${CONNECTIONS}"
  wrk -t2 -c "${CONNECTIONS}" -d "${DURATION}" "${TARGET_URL}" | tee "${OUT_FILE}"
  info "Saved benchmark output to ${OUT_FILE}"
elif command -v ab >/dev/null 2>&1; then
  OUT_FILE="${OUT_DIR}/ab-${TARGET_ID}-${TIMESTAMP}.txt"
  info "wrk not found; running ApacheBench: requests=${REQUESTS}, concurrency=${CONNECTIONS}"
  ab -n "${REQUESTS}" -c "${CONNECTIONS}" "${TARGET_URL}/" | tee "${OUT_FILE}"
  info "Saved benchmark output to ${OUT_FILE}"
else
  OUT_FILE="${OUT_DIR}/curl-${TARGET_ID}-${TIMESTAMP}.csv"
  info "No wrk or ab found; running a simple sequential curl fallback with ${REQUESTS} requests."
  printf 'request,http_code,time_total\n' > "${OUT_FILE}"
  for request_id in $(seq 1 "${REQUESTS}"); do
    curl -sS -o /dev/null -w "${request_id},%{http_code},%{time_total}\n" "${TARGET_URL}" >> "${OUT_FILE}"
  done
  awk -F, '
    NR > 1 {
      count++;
      total += $3;
      if (min == "" || $3 < min) min = $3;
      if ($3 > max) max = $3;
      if ($2 != 200) failures++;
    }
    END {
      if (count == 0) {
        print "No samples collected.";
        exit 1;
      }
      printf "Requests: %d\n", count;
      printf "Failures: %d\n", failures + 0;
      printf "Average latency: %.6fs\n", total / count;
      printf "Minimum latency: %.6fs\n", min;
      printf "Maximum latency: %.6fs\n", max;
    }
  ' "${OUT_FILE}"
  info "Saved curl fallback benchmark output to ${OUT_FILE}"
fi
