#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command nginx

"${PROJECT_ROOT}/scripts/generate-dev-cert.sh"

BASELINE_ROOT="${RUNTIME_DIR}/baseline-nginx"
BASELINE_CONF="${BASELINE_ROOT}/nginx.conf"
BASELINE_LOGS="${BASELINE_ROOT}/logs"
BASELINE_TEMP="${BASELINE_ROOT}/tmp"
ENABLE_RATE_LIMIT="${ENABLE_RATE_LIMIT:-0}"

mkdir -p "${BASELINE_LOGS}" \
  "${BASELINE_TEMP}/client_body" \
  "${BASELINE_TEMP}/proxy" \
  "${BASELINE_TEMP}/fastcgi" \
  "${BASELINE_TEMP}/uwsgi" \
  "${BASELINE_TEMP}/scgi"

RATE_LIMIT_ZONE=""
RATE_LIMIT_LOCATION=""
if [ "${ENABLE_RATE_LIMIT}" = "1" ]; then
  RATE_LIMIT_ZONE='    limit_req_zone $binary_remote_addr zone=perip:10m rate=20r/s;'
  RATE_LIMIT_LOCATION='            limit_req zone=perip burst=40 nodelay;'
fi

cat > "${BASELINE_CONF}" <<EOF
worker_processes  1;
error_log ${BASELINE_LOGS}/error.log warn;
pid ${BASELINE_ROOT}/nginx.pid;

events {
    worker_connections 1024;
}

http {
    include       /etc/nginx/mime.types;
    default_type  application/octet-stream;

    access_log ${BASELINE_LOGS}/access.log;
    sendfile on;
    keepalive_timeout 65;

    client_body_temp_path ${BASELINE_TEMP}/client_body;
    proxy_temp_path ${BASELINE_TEMP}/proxy;
    fastcgi_temp_path ${BASELINE_TEMP}/fastcgi;
    uwsgi_temp_path ${BASELINE_TEMP}/uwsgi;
    scgi_temp_path ${BASELINE_TEMP}/scgi;

${RATE_LIMIT_ZONE}

    server {
        listen 127.0.0.1:${BASELINE_PORT};
        server_name localhost;
        root ${PROJECT_ROOT}/site;
        index index.html;

        location / {
${RATE_LIMIT_LOCATION}
            try_files \$uri \$uri/ =404;
        }
    }

    server {
        listen 127.0.0.1:${BASELINE_HTTPS_PORT} ssl;
        server_name localhost;
        root ${PROJECT_ROOT}/site;
        index index.html;

        ssl_certificate ${PROJECT_ROOT}/certs/server.crt;
        ssl_certificate_key ${PROJECT_ROOT}/certs/server.key;
        ssl_protocols TLSv1.2 TLSv1.3;
        ssl_prefer_server_ciphers on;

        location / {
${RATE_LIMIT_LOCATION}
            try_files \$uri \$uri/ =404;
        }
    }
}
EOF

if [ -f "${BASELINE_ROOT}/nginx.pid" ]; then
  nginx -p "${BASELINE_ROOT}" -c "${BASELINE_CONF}" -s stop >/dev/null 2>&1 || true
fi

info "Starting baseline Ubuntu NGINX at http://127.0.0.1:${BASELINE_PORT} and https://127.0.0.1:${BASELINE_HTTPS_PORT}"
nginx -p "${BASELINE_ROOT}" -c "${BASELINE_CONF}"

info "Baseline NGINX started. Stop it with:"
info "nginx -p '${BASELINE_ROOT}' -c '${BASELINE_CONF}' -s stop"
