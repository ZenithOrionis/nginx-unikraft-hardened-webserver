# Project Implementation Status

This document tracks the verified features, operational limitations, and academic milestones achieved for the NGINX-Unikraft project.

---

## ✅ Verified Working & Polished Features

*   **Virtualization Core:** WSL2 Ubuntu environment is verified. `/dev/kvm` hardware acceleration is active and passes QEMU/KVM startup tests.
*   **Networking Layer:** TAP/TUN capabilities (`/dev/net/tun` and `ip tuntap` utility) are configured.
*   **Unikraft Stack:** KraftKit CLI tool is functional. The official Unikraft NGINX package `unikraft.org/nginx:1.25` compiles and deploys seamlessly.
*   **Port Allocations & Endpoints:**
    *   **Hardened Unikraft Server:** Active on HTTP Port `8080` and HTTPS Port `8443`.
    *   **Traditional Ubuntu Server Baseline:** Active on HTTP Port `8088` and HTTPS Port `8444`.
*   **Interactive Demonstration Dashboard:**
    *   Developed a premium glassmorphic dark-mode user interface.
    *   Client-side JavaScript auto-detects the port (8080/8443 vs 8088/8444) to apply distinct styling: green cybernetic dark mode for Unikernel vs orange/aubergine administration console style for Ubuntu.
    *   Calculates client-side page load latency using the browser's Navigation Timing API.
    *   Integrates an interactive navigation hub allowing immediate real-time comparison switching.
*   **Rate Limiting:** Fully configured and verified via `ENABLE_RATE_LIMIT=1` environment checks.
*   **Local TLS Certifications:** Generated dev certificates (`scripts/generate-dev-cert.sh`) to support TLS connections on ports 8443 and 8444.
*   **Academic Deliverables:** Completed the FYP report (`fyp-report.md`) and benchmark data tables (`benchmark-results.md`).

---

## ⚠️ Known Virtualization Limitations

*   **Host Volume Read-Only Flags:** The KraftKit CLI tool currently rejects the `:ro` write-protection mount suffix on this host (`host:container:ro`). As a result, static files are mounted as standard binds.
*   **LWIP Buffer Limits:** High concurrency benchmarks (&gt; 100 concurrent connections) on the Unikraft instance show read socket errors. This is due to lightweight TCP/IP library limits inside the unikernel combined with QEMU's virtual port-forwarding layer on WSL2.
*   **Local Certificate Authority:** Dev certificates are self-signed for loopback experimentation and will trigger browser security warnings (which can be bypassed for the demo).

---

## 📈 Next Steps (For Evaluation)

To demonstrate this prototype in a live presentation:

1.  **Launch both targets:**
    ```powershell
    # Terminal 1 - Start Hardened Unikernel NGINX (Port 8080 / 8443)
    wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/run-unikraft-nginx.sh"

    # Terminal 2 - Start Ubuntu NGINX Baseline (Port 8088 / 8444)
    wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/run-baseline-nginx.sh"
    ```

2.  **Open browser endpoints:**
    *   Open [http://127.0.0.1:8080](http://127.0.0.1:8080) to inspect the green **Unikernel Dashboard**.
    *   Click the link in the "Navigation Hub" to jump to [http://127.0.0.1:8088](http://127.0.0.1:8088) and observe the theme shift to the orange **Ubuntu Baseline**.

3.  **Run benchmarks live:**
    ```powershell
    wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/benchmark.sh http://127.0.0.1:8080"
    wsl -d Ubuntu -e bash -lc "cd /mnt/c/Users/Saphiya/Downloads/NGINX && ./scripts/benchmark.sh http://127.0.0.1:8088"
    ```
