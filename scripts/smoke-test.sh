#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command curl

TARGET_URL="${1:-$(project_url "${HOST_PORT}")}"
CURL_FLAGS=(-sS)

if [[ "${TARGET_URL}" == https://* ]]; then
  CURL_FLAGS=(-k -sS)
fi

info "Testing ${TARGET_URL}"

status_code="$(curl "${CURL_FLAGS[@]}" -o "${RUNTIME_DIR}/smoke-body.html" -w '%{http_code}' "${TARGET_URL}")"

if [ "${status_code}" != "200" ]; then
  fail "Expected HTTP 200, got ${status_code}."
fi

if ! grep -q "FYP Prototype Evaluation" "${RUNTIME_DIR}/smoke-body.html"; then
  fail "Response body did not contain the expected project title."
fi

info "Smoke test passed with HTTP ${status_code}."
