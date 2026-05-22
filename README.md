# Hardened Unikernel NGINX on Unikraft

This repository contains a local evaluation and implementation scaffold for running **NGINX as a hardened Unikraft unikernel** under Ubuntu on WSL2, alongside a comparable **traditional Ubuntu-based NGINX baseline** and repeatable automation tooling.

The project is structured to demonstrate the security, resource efficiency, and performance benefits of a stripped-down, single-purpose virtual machine image (unikernel) compared to a conventional, general-purpose operating system deployment.

---

## 🚀 Quick Start (Demonstration Mode)

The project includes scripts to run both servers concurrently on a local host. To test and compare, execute the steps below:

### 1. Start the Hardened Unikernel Web Server
Run the Unikraft unikernel via QEMU/KVM:
```powershell
# In PowerShell:
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/verify-environment.sh"
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/run-unikraft-nginx.sh"
```
*   **HTTP Address:** [http://127.0.0.1:8080](http://127.0.0.1:8080)
*   **HTTPS (TLS) Address:** [https://127.0.0.1:8443](https://127.0.0.1:8443) (Self-signed certificate)

### 2. Start the Traditional Linux NGINX Baseline
Run the standard Ubuntu-packaged NGINX system daemon:
```powershell
# In PowerShell:
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/run-baseline-nginx.sh"
```
*   **HTTP Address:** [http://127.0.0.1:8088](http://127.0.0.1:8088)
*   **HTTPS (TLS) Address:** [https://127.0.0.1:8444](https://127.0.0.1:8444) (Self-signed certificate)

---

## 🖥️ Live Demonstration & UI Showcase

The static landing page serves as an **interactive comparison dashboard**. By opening both servers in your browser, you will notice:

1.  **Dynamic Identification:** 
    *   Visiting `http://127.0.0.1:8080` displays a sleek **glowing green cybernetic dark mode** indicating a hardened unikernel. It highlights the Unikraft specifications and security advantages (Zero SSH attack surface, immutable filesystem, minimal kernel footprint).
    *   Visiting `http://127.0.0.1:8088` displays a **corporate dark slate/orange theme** indicating the Ubuntu OS baseline. It highlights the traditional Linux process model and its larger footprint.
2.  **Navigation Hub:** The page includes a dynamic redirection panel that lets you switch between the running servers instantly while maintaining your connection protocol (HTTP/HTTPS).
3.  **Real-Time Diagnostics:** The bottom terminal console calculates your actual page load latency using the browser's Navigation Timing API and retrieves the specific server banner details.

---

## 📂 Project Structure

| Path | Purpose |
| --- | --- |
| `site/` | Polished web content, styles, and Javascript served by both servers. |
| `configs/unikraft/` | NGINX configurations for HTTPS, rate limiting, and normal Unikraft runs. |
| `scripts/verify-environment.sh` | Checks WSL2, KVM access, TUN/TAP interfaces, KraftKit, and benchmark tools. |
| `scripts/generate-dev-cert.sh` | Generates a local self-signed TLS certificate for HTTPS testing. |
| `scripts/run-unikraft-nginx.sh` | Runs the official Unikraft NGINX package, mounting static content and custom configuration. |
| `scripts/run-baseline-nginx.sh` | Runs local Ubuntu NGINX with equivalent configurations for comparative testing. |
| `scripts/smoke-test.sh` | Quick curl-based verification of HTTP/HTTPS responses. |
| `scripts/benchmark.sh` | Automated benchmark using `wrk` (or fallback tools). |
| `scripts/service-scan.sh` | Performs a local security port scan with `nmap` to analyze exposed services. |
| `scripts/stop-unikraft.sh` | Terminates and cleans up the running KraftKit instance. |
| `docs/fyp-report.md` | Academic FYP project report. |
| `docs/benchmark-results.md` | Performance and nmap service scan results. |
| `docs/implementation-status.md` | Current verified milestones and remaining work. |

---

## 📊 Evaluation & Useful Commands

### Running Performance Benchmarks
To benchmark the active servers (measure requests/sec and latency):
```powershell
# Benchmark Unikraft HTTP
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/benchmark.sh http://127.0.0.1:8080"

# Benchmark Ubuntu Baseline HTTP
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/benchmark.sh http://127.0.0.1:8088"
```

### Performing Security Port Scans
To scan exposed ports and verify that only the necessary web server ports are active:
```powershell
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/service-scan.sh 127.0.0.1"
```

### Enable Rate Limiting
To test rate-limited configurations on either server, set the environment variable:
```powershell
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ENABLE_RATE_LIMIT=1 ./scripts/run-unikraft-nginx.sh"
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ENABLE_RATE_LIMIT=1 ./scripts/run-baseline-nginx.sh"
```

### Shutting Down Servers
```powershell
# Stop Unikraft unikernel:
wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/stop-unikraft.sh"

# Stop Ubuntu NGINX baseline:
wsl -d Ubuntu -e bash -lc "nginx -p /mnt/c/Users/Saphiya/Downloads/NGINX/.runtime/baseline-nginx -c /mnt/c/Users/Saphiya/Downloads/NGINX/.runtime/baseline-nginx/nginx.conf -s stop"
```
