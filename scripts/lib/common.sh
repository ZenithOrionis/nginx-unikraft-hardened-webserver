#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
RUNTIME_DIR="${PROJECT_ROOT}/.runtime"
UNIKRAFT_INSTANCE_NAME="${UNIKRAFT_INSTANCE_NAME:-nginx-unikraft-fyp}"
UNIKRAFT_PACKAGE="${UNIKRAFT_PACKAGE:-unikraft.org/nginx:1.25}"
HOST_PORT="${HOST_PORT:-8080}"
HTTPS_PORT="${HTTPS_PORT:-8443}"
BASELINE_PORT="${BASELINE_PORT:-8088}"
BASELINE_HTTPS_PORT="${BASELINE_HTTPS_PORT:-8444}"

mkdir -p "${RUNTIME_DIR}"

info() {
  printf '[info] %s\n' "$*"
}

warn() {
  printf '[warn] %s\n' "$*" >&2
}

fail() {
  printf '[error] %s\n' "$*" >&2
  exit 1
}

require_command() {
  local command_name="$1"
  command -v "${command_name}" >/dev/null 2>&1 || fail "Missing required command: ${command_name}"
}

project_url() {
  local port="$1"
  printf 'http://127.0.0.1:%s' "${port}"
}
