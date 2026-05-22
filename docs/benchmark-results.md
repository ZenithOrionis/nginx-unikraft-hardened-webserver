# Local Benchmark & Service Scan Results

This document summarizes the performance measurements and service-scan analysis collected on the local Windows 11 + Ubuntu WSL2 environment. These records serve as comparative evidence for the Final Year Project.

---

## 🎯 Port Assignment Reference

To prevent any confusion during testing and evaluation:
*   **Unikraft Unikernel NGINX (Experimental):** Runs on Port **`8080`** (HTTP) and Port **`8443`** (HTTPS/TLS).
*   **Ubuntu NGINX Baseline (Traditional):** Runs on Port **`8088`** (HTTP) and Port **`8444`** (HTTPS/TLS).

---

## 📊 Performance Benchmarks (Test Matrix)

Benchmarks were run under controlled conditions using `wrk` (2 threads, 10-second duration) to evaluate latency, throughput, and request handling capabilities.

| Target | Deployment | Protocol | Port | Concurrency | Requests/sec | Avg Latency | Transfer/sec | Verification Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `http://127.0.0.1:8080` | **Unikraft NGINX** | HTTP | 8080 | 100 conns | **921.57** | **112.95 ms** | 1.47 MB/s | 154 read socket errors & 8 timeouts (virtual network limits) |
| `http://127.0.0.1:8088` | Ubuntu NGINX | HTTP | 8088 | 100 conns | 296.65 | 331.21 ms | 486.98 KB/s | No socket errors reported |
| `https://127.0.0.1:8443` | **Unikraft NGINX** | HTTPS | 8443 | 50 conns | **875.59** | **54.02 ms** | 1.40 MB/s | Verified with local self-signed TLS cert |
| `https://127.0.0.1:8444` | Ubuntu NGINX | HTTPS | 8444 | 50 conns | 289.40 | 170.48 ms | 475.09 KB/s | Verified with local self-signed TLS cert |

### Performance Visualization

#### 1. Throughput (Requests per Second)
The Unikraft unikernel shows a throughput advantage of over 3x compared to the baseline Ubuntu server:
![Requests Per Second Comparison](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_rps.png)

#### 2. Latency (Average Latency)
The Unikraft unikernel reduces average request latency by approximately 3x:
![Average Latency Comparison](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_latency.png)

---

## 🔍 Security Service Scan (Nmap Analysis)

An active port scan was executed against the local loopback adapter (`127.0.0.1`) using `nmap` to analyze exposed services and confirm attack-surface minimization:

| Port | State | Service | Software Fingerprint | Deployment Identity |
| :---: | :---: | :--- | :--- | :--- |
| **8080** | Open | HTTP | `nginx 1.25.3` | **Unikraft Unikernel** |
| **8088** | Open | HTTP | `nginx 1.24.0 (Ubuntu)` | **Ubuntu Linux Baseline** |
| **8443** | Open | HTTPS | `ssl/http nginx 1.25.3` | **Unikraft Unikernel** |
| **8444** | Open | HTTPS | `ssl/http nginx 1.24.0` | **Ubuntu Linux Baseline** |
| 80 | Closed | HTTP | -- | -- |
| 443 | Closed | HTTPS | -- | -- |

### Security Observations
1.  **Exposed Ports:** The Unikraft environment exposes *only* ports 8080 and 8443. No administrative ports (e.g., SSH on port 22 or auxiliary management ports) are present.
2.  **Fingerprint Analysis:** The Unikraft instance advertises NGINX `1.25.3` directly, running in a clean execution context. The baseline instance identifies itself as NGINX `1.24.0 (Ubuntu)` indicating a traditional general-purpose operating system configuration.

---

## 💡 Interpretation and Evaluation Notes

1.  **Requests & Latency Performance:** The Unikraft unikernel achieved ~3x higher requests per second and ~3x lower average latency compared to the baseline Ubuntu NGINX instance inside WSL2. This is attributed to the minimized stack, absence of multi-user process scheduling, and reduced packet-handling traversal overhead in the library operating system.
2.  **Socket Errors under Load:** The Unikraft HTTP run at 100 concurrent connections reported 154 read socket errors. This indicates that while the unikernel is extremely fast, its lightweight network stack (LWIP) or the QEMU port-forwarding layer on WSL2 encounters buffer/connection limits under sustained high concurrency. In actual deployment environments (e.g. bare-metal or cloud KVM), network tuning can mitigate this.
3.  **Experimental Context:** These results are collected on a Windows 11 host using WSL2. They serve as valuable comparative prototype metrics rather than general-purpose bare-metal performance benchmarks.
