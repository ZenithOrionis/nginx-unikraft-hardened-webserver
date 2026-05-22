#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command openssl

CERT_DIR="${PROJECT_ROOT}/certs"
CERT_PATH="${CERT_DIR}/server.crt"
KEY_PATH="${CERT_DIR}/server.key"

mkdir -p "${CERT_DIR}"

if [ -f "${CERT_PATH}" ] && [ -f "${KEY_PATH}" ]; then
  info "Development TLS certificate already exists in ${CERT_DIR}."
  exit 0
fi

info "Generating self-signed development TLS certificate for localhost."
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout "${KEY_PATH}" \
  -out "${CERT_PATH}" \
  -subj "/CN=localhost" \
  -addext "subjectAltName=DNS:localhost,IP:127.0.0.1"

chmod 600 "${KEY_PATH}"
chmod 644 "${CERT_PATH}"

info "Generated ${CERT_PATH} and ${KEY_PATH}."
