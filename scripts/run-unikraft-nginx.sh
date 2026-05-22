#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

require_command kraft
require_command curl

UNIKRAFT_NGINX_CONF="${UNIKRAFT_NGINX_CONF:-nginx.conf}"
if [ "${ENABLE_RATE_LIMIT:-0}" = "1" ] && [ "${UNIKRAFT_NGINX_CONF}" = "nginx.conf" ]; then
  UNIKRAFT_NGINX_CONF="nginx-rate-limit.conf"
fi

if [ ! -d "${PROJECT_ROOT}/site" ]; then
  fail "Static site directory not found: ${PROJECT_ROOT}/site"
fi

"${PROJECT_ROOT}/scripts/generate-dev-cert.sh"

if ! kraft pkg info "${UNIKRAFT_PACKAGE}" >/dev/null 2>&1; then
  info "Refreshing KraftKit package metadata."
  KRAFTKIT_NO_PROMPT=1 KRAFTKIT_NO_CHECK_UPDATES=true kraft pkg update
fi

info "Removing any previous instance named ${UNIKRAFT_INSTANCE_NAME}."
KRAFTKIT_NO_PROMPT=1 KRAFTKIT_NO_CHECK_UPDATES=true kraft rm "${UNIKRAFT_INSTANCE_NAME}" >/dev/null 2>&1 || true

info "Starting ${UNIKRAFT_PACKAGE} on $(project_url "${HOST_PORT}") and https://127.0.0.1:${HTTPS_PORT}."
info "Static content is mounted from ${PROJECT_ROOT}/site to /wwwroot."
info "NGINX config: /config/${UNIKRAFT_NGINX_CONF}"

KRAFTKIT_NO_PROMPT=1 KRAFTKIT_NO_CHECK_UPDATES=true kraft run \
  --name "${UNIKRAFT_INSTANCE_NAME}" \
  --plat qemu \
  --memory 128Mi \
  --detach \
  --port "${HOST_PORT}:80" \
  --port "${HTTPS_PORT}:443" \
  --volume "${PROJECT_ROOT}/site:/wwwroot" \
  --volume "${PROJECT_ROOT}/configs/unikraft:/config" \
  --volume "${PROJECT_ROOT}/certs:/certs" \
  "${UNIKRAFT_PACKAGE}" \
  -- /usr/bin/nginx -c "/config/${UNIKRAFT_NGINX_CONF}"

info "Waiting for HTTP and HTTPS readiness."
for attempt in $(seq 1 30); do
  if curl -fsS "$(project_url "${HOST_PORT}")" >/dev/null 2>&1; then
    if curl -kfsS "https://127.0.0.1:${HTTPS_PORT}" >/dev/null 2>&1; then
      info "Unikraft NGINX is ready at $(project_url "${HOST_PORT}") and https://127.0.0.1:${HTTPS_PORT}."
      exit 0
    fi
  fi
  sleep 1
done

warn "The instance started but HTTP/HTTPS did not become ready within 30 seconds."
warn "Inspect logs with: wsl -d Ubuntu -e bash -lc 'kraft logs ${UNIKRAFT_INSTANCE_NAME}'"
exit 1
