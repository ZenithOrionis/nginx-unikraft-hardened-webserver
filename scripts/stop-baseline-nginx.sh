#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

BASELINE_ROOT="${RUNTIME_DIR}/baseline-nginx"
BASELINE_CONF="${BASELINE_ROOT}/nginx.conf"

if command -v nginx >/dev/null 2>&1 && [ -f "${BASELINE_CONF}" ]; then
  nginx -p "${BASELINE_ROOT}" -c "${BASELINE_CONF}" -s stop >/dev/null 2>&1 || true
fi

info "Stopped baseline NGINX if it was running."
