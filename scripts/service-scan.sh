#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command nmap

TARGET="${1:-127.0.0.1}"
PORTS="${PORTS:-80,443,8080,8088,8443,8444}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT_DIR="${PROJECT_ROOT}/benchmarks"
OUT_FILE="${OUT_DIR}/nmap-${TARGET}-${TIMESTAMP}.txt"
mkdir -p "${OUT_DIR}"

info "Scanning ${TARGET} ports ${PORTS}"
nmap -sV -p "${PORTS}" "${TARGET}" | tee "${OUT_FILE}"
info "Saved scan output to ${OUT_FILE}"
