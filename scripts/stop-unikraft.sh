#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command kraft

KRAFTKIT_NO_PROMPT=1 KRAFTKIT_NO_CHECK_UPDATES=true kraft stop "${UNIKRAFT_INSTANCE_NAME}" >/dev/null 2>&1 || true
KRAFTKIT_NO_PROMPT=1 KRAFTKIT_NO_CHECK_UPDATES=true kraft rm "${UNIKRAFT_INSTANCE_NAME}" >/dev/null 2>&1 || true

info "Stopped and removed ${UNIKRAFT_INSTANCE_NAME} if it existed."
