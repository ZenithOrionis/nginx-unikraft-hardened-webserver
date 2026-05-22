#!/usr/bin/env bash
set -euo pipefail

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib/common.sh"

info "Project root: ${PROJECT_ROOT}"

if ! grep -qi microsoft /proc/version; then
  warn "This does not appear to be a WSL2 kernel. Continue only if this is intentional."
fi

info "Kernel: $(uname -r)"

if [ ! -e /dev/kvm ]; then
  fail "/dev/kvm is missing. Enable nested virtualization for WSL2 before running QEMU/KVM."
fi

if [ ! -r /dev/kvm ] || [ ! -w /dev/kvm ]; then
  fail "/dev/kvm exists but is not readable/writable by the current user. Check the kvm group and /dev/kvm permissions."
fi

if ! grep -Eq '\b(vmx|svm)\b' /proc/cpuinfo; then
  fail "No CPU virtualization flag (vmx or svm) is visible in /proc/cpuinfo."
fi

require_command qemu-system-x86_64
require_command kraft
require_command ip
require_command curl

if ! qemu-system-x86_64 -accel help | grep -q '^kvm$'; then
  fail "QEMU is installed but does not advertise KVM acceleration."
fi

if [ ! -e /dev/net/tun ]; then
  fail "/dev/net/tun is missing. TAP/TUN networking is unavailable."
fi

if ! { ip tuntap help 2>&1 || true; } | grep -q 'Usage: ip tuntap'; then
  fail "'ip tuntap' is unavailable."
fi

info "KVM smoke test: starting a minimal QEMU/KVM process for 2 seconds."
set +e
timeout 2 qemu-system-x86_64 \
  -accel kvm \
  -machine none \
  -display none \
  -nodefaults \
  -serial none \
  -monitor none >/tmp/nginx-fyp-qemu-kvm.out 2>&1
qemu_status=$?
set -e

if [ "${qemu_status}" -ne 124 ]; then
  cat /tmp/nginx-fyp-qemu-kvm.out >&2 || true
  fail "QEMU/KVM did not stay alive for the smoke-test window."
fi

info "KVM smoke test passed."

if command -v nginx >/dev/null 2>&1; then
  info "Baseline nginx: $(nginx -v 2>&1)"
else
  warn "Baseline nginx is not installed. Install it in Ubuntu before running scripts/run-baseline-nginx.sh."
fi

if command -v wrk >/dev/null 2>&1; then
  info "wrk benchmark tool is available."
else
  warn "wrk is not installed. scripts/benchmark.sh will fall back to ab if available."
fi

if command -v ab >/dev/null 2>&1; then
  info "ApacheBench is available."
else
  warn "ApacheBench is not installed. Install apache2-utils for ab benchmarks."
fi

if command -v nmap >/dev/null 2>&1; then
  info "nmap is available for exposed-service checks."
else
  warn "nmap is not installed. Service-scan tests will need it later."
fi

info "KraftKit: $(KRAFTKIT_NO_CHECK_UPDATES=true kraft version)"
info "Environment verification complete."
