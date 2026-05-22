# Implementation of a Hardened Unikernel-Based Web Server Using NGINX and Unikraft

## Abstract

Traditional web servers are commonly deployed on general-purpose operating systems that include broad kernel functionality, background services, package managers, user accounts, shells, device drivers, and libraries that are not required for serving static web content. Although this model is flexible and familiar, it increases the attack surface, resource footprint, boot latency, and maintenance burden of the deployment.

This project proposes the implementation and evaluation of a hardened web server architecture in which NGINX is deployed as a unikernel using Unikraft and executed through QEMU/KVM inside Ubuntu on Windows Subsystem for Linux 2 (WSL2). The objective is to reduce unnecessary system components while preserving the ability to serve static web content over HTTPS. The project includes security hardening, syscall and service minimization, read-only filesystem design, benchmarking against a traditional Ubuntu-based NGINX baseline, and analysis of the resulting security and performance characteristics.

The expected contribution is a practical and reproducible academic implementation model for lightweight, isolated, and hardened web serving on a consumer-grade Windows 11 host without requiring dedicated bare-metal Linux infrastructure or cloud deployment.

## 1. Introduction

Web servers are critical infrastructure components in modern networked systems. They are frequently exposed to public or semi-public networks, making them attractive targets for remote exploitation, misconfiguration abuse, denial-of-service attacks, and persistence attempts. Conventional deployments usually run web servers on full Linux distributions, even when the application only needs a narrow set of capabilities such as TCP/IP networking, TLS, static file access, and request handling.

Unikernels offer an alternative model. A unikernel combines the application and only the required operating-system components into a single-purpose machine image. Instead of running a general-purpose userspace above a broad kernel, the application is linked with a minimal set of libraries, drivers, and runtime components. This can reduce the number of exposed interfaces and improve startup time, memory consumption, and operational simplicity.

This project applies the unikernel model to NGINX using Unikraft. The system is designed to run locally on a Windows 11 host using Ubuntu under WSL2, with QEMU/KVM providing virtualization support for the unikernel instance. The project is both implementation-oriented and research-oriented: it aims to build a working hardened deployment and evaluate it against a conventional Ubuntu-based NGINX baseline.

## 2. Problem Statement

Traditional NGINX deployments on general-purpose operating systems include many components that are not necessary for static web serving. These components may include interactive shells, SSH services, package managers, writable system directories, broad syscall availability, unused libraries, and additional kernel subsystems. Each additional component increases the system's potential attack surface and operational complexity.

The problem addressed by this project is how to implement a lightweight, hardened, and measurable NGINX web server deployment using a unikernel architecture while maintaining practical local development and testing on Windows 11 through WSL2.

The project investigates whether an NGINX unikernel built with Unikraft can provide a smaller and more security-focused runtime than a traditional Ubuntu-based NGINX deployment, while also improving measurable properties such as boot time, image size, memory usage, and request latency.

## 3. Objectives

### 3.1 Primary Objectives

The primary objectives of this project are:

- Deploy NGINX as a unikernel using Unikraft.
- Execute the unikernel through QEMU/KVM inside Ubuntu on WSL2.
- Harden the web server against common attack vectors.
- Reduce the attack surface compared to a traditional Ubuntu-based NGINX deployment.
- Benchmark performance and resource usage against the baseline deployment.

### 3.2 Secondary Objectives

The secondary objectives are:

- Reduce boot time compared to a conventional Ubuntu-based deployment.
- Reduce runtime memory usage.
- Improve or maintain acceptable request latency and throughput.
- Analyze syscall and component minimization.
- Demonstrate a lightweight secure deployment architecture suitable for academic experimentation.

## 4. Scope

### 4.1 Included Scope

This project includes:

- Unikraft setup and configuration.
- NGINX unikernel deployment.
- QEMU/KVM virtualization inside Ubuntu on WSL2.
- HTTPS/TLS configuration.
- Read-only filesystem design.
- Removal of unnecessary services such as SSH.
- Syscall and runtime component minimization.
- Rate limiting configuration.
- Static web page serving.
- Threat modeling.
- Security testing and attack surface comparison.
- Performance benchmarking against a traditional Ubuntu + NGINX baseline.
- Documentation of setup, architecture, benchmarking, and evaluation results.

### 4.2 Excluded Scope

This project does not include:

- Distributed clustering.
- Kubernetes orchestration.
- Cloud deployment.
- Auto-scaling infrastructure.
- Persistent database services.
- Multi-node deployment.
- Web Application Firewall integration.
- Production CI/CD automation.

## 5. System Architecture

The system is designed to run on a Windows 11 host using WSL2 as the Linux execution environment. Ubuntu inside WSL2 provides the build and runtime environment for QEMU/KVM and Unikraft tooling. The unikernel instance contains NGINX, a minimal runtime, required networking support, and TLS support.

```text
+----------------------------------------------------------------+
|                     Windows 11 Host Machine                    |
|                                                                |
|  +----------------------------------------------------------+  |
|  |                    WSL2 Ubuntu Instance                  |  |
|  |                                                          |  |
|  |  +----------------------------------------------------+  |  |
|  |  |             QEMU/KVM Virtualization Layer           |  |  |
|  |  +----------------------------------------------------+  |  |
|  |                            |                             |  |
|  |                            v                             |  |
|  |  +----------------------------------------------------+  |  |
|  |  |            Unikraft Unikernel Instance             |  |  |
|  |  |                                                    |  |  |
|  |  |   +--------------------------------------------+   |  |  |
|  |  |   |               NGINX Server                 |   |  |  |
|  |  |   +--------------------------------------------+   |  |  |
|  |  |                                                    |  |  |
|  |  |  Minimal Drivers + TCP/IP Stack + TLS Support     |  |  |
|  |  +----------------------------------------------------+  |  |
|  +----------------------------------------------------------+  |
+----------------------------------------------------------------+
```

### 5.1 Network Flow

```text
Client Request
     |
     v
Windows Host Network Interface
     |
     v
WSL2 Ubuntu Network Environment
     |
     v
QEMU Virtual Network Interface
     |
     v
Unikraft TCP/IP Stack
     |
     v
NGINX Web Server
     |
     v
Static Web Content Response
```

### 5.2 Boot Process

```text
Launch QEMU/KVM
     |
     v
Load Unikraft Image
     |
     v
Initialize Minimal Runtime and Drivers
     |
     v
Initialize Network Stack
     |
     v
Start NGINX
     |
     v
Serve HTTPS Requests
```

## 6. Technology Stack

| Component | Technology |
| --- | --- |
| Host operating system | Windows 11 |
| Linux environment | Ubuntu on WSL2 |
| Virtualization | QEMU/KVM |
| Unikernel framework | Unikraft |
| Web server | NGINX |
| Build tools | GCC, Make, KraftKit |
| Networking | TAP/TUN |
| TLS library | OpenSSL or mbedTLS |
| Benchmarking tools | ApacheBench, wrk |
| Monitoring tools | htop, vmstat, perf, timing scripts |

## 7. Functional Requirements

| ID | Requirement | Priority |
| --- | --- | --- |
| FR-1 | The system shall run NGINX as a unikernel using Unikraft. | High |
| FR-2 | The system shall support HTTPS/TLS communication. | High |
| FR-3 | The system shall boot using QEMU/KVM virtualization. | High |
| FR-4 | The system shall expose only required services. | High |
| FR-5 | The system shall disable SSH entirely. | High |
| FR-6 | The system shall serve static web pages. | High |
| FR-7 | The system shall support request logging where compatible with the unikernel filesystem design. | Medium |
| FR-8 | The system shall support configurable rate limiting. | High |
| FR-9 | The system shall implement read-only filesystem access for deployed content and configuration. | High |
| FR-10 | The system shall support benchmarking with tools such as ApacheBench and wrk. | High |
| FR-11 | The system shall run locally on a Windows 11 host using Ubuntu under WSL2. | High |
| FR-12 | The system shall support QEMU/KVM execution inside WSL2 where hardware virtualization is available. | High |
| FR-13 | The system shall support local-only experimentation without requiring cloud infrastructure. | High |

## 8. Non-Functional Requirements

| Category | Requirement |
| --- | --- |
| Security | The deployment shall minimize attack surface by including only required runtime components. |
| Performance | The unikernel deployment should achieve faster boot time than the Ubuntu baseline. |
| Efficiency | The unikernel deployment should use less memory than the Ubuntu baseline. |
| Compatibility | The project shall operate on Windows 11 with Ubuntu under WSL2. |
| Isolation | The NGINX unikernel shall execute inside a QEMU/KVM virtualized environment. |
| Reliability | The server shall remain stable under planned benchmark loads. |
| Maintainability | Configuration and documentation shall be modular and reproducible. |
| Portability | Tooling shall rely on open-source Linux-compatible technologies. |

## 9. Security Design

### 9.1 Minimal Attack Surface

The unikernel image will include only the components required to run NGINX, serve static files, provide networking, and support TLS. Unnecessary system services, general-purpose userspace utilities, package managers, and interactive administrative interfaces will be excluded from the runtime image.

### 9.2 SSH Elimination

SSH will not be included in the unikernel runtime. Administrative access will occur through build-time configuration and controlled image generation rather than runtime shell access. This removes an entire class of remote login, credential, and shell-based attack paths.

### 9.3 Read-Only Filesystem

The deployed filesystem should be configured as read-only wherever possible. Static content, NGINX configuration, and TLS material should be treated as immutable runtime artifacts. This reduces the risk of unauthorized modification and malware persistence after exploitation.

### 9.4 TLS/HTTPS Security

HTTPS will be enabled using a supported TLS library such as OpenSSL or mbedTLS. Weak protocols and cipher suites should be disabled. TLS configuration should prioritize modern protocol versions and secure cipher selection compatible with the selected Unikraft and NGINX build.

### 9.5 Syscall and Component Minimization

The unikernel configuration should avoid exposing unnecessary kernel interfaces and runtime capabilities. Where Unikraft configuration permits, only the libraries, drivers, and features required by NGINX should be enabled.

### 9.6 Rate Limiting

NGINX rate limiting will be configured to reduce the impact of excessive request bursts and simple denial-of-service attempts. Rate limiting will be evaluated as part of the functional and security testing strategy.

## 10. Threat Model

| Threat | Impact | Mitigation |
| --- | --- | --- |
| Remote code execution in web server | Attacker may attempt to execute arbitrary code through NGINX or dependencies. | Minimize runtime components and remove shell access. |
| Unauthorized administrative access | Attacker may attempt login or remote administration. | Exclude SSH and interactive login services from the unikernel. |
| Filesystem tampering | Attacker may attempt to modify configuration or hosted content. | Use read-only filesystem design and immutable runtime image. |
| Malware persistence | Attacker may attempt to persist across restarts. | Use image-based immutable deployment and rebuild for changes. |
| Denial of service | Attacker may overload server with excessive requests. | Configure rate limiting and evaluate behavior under load. |
| Privilege escalation | Attacker may exploit broad kernel features or services. | Reduce exposed kernel interfaces and remove unnecessary components. |
| Attack surface expansion through baseline OS services | Traditional OS services may introduce unrelated vulnerabilities. | Compare unikernel deployment with minimal included libraries and services. |

## 11. Implementation Plan

The implementation will proceed in controlled phases to allow for direct comparative analysis between the experimental unikernel and standard Linux environment.

### 11.1 Baseline Deployment

First, a conventional Ubuntu-based NGINX deployment is configured inside WSL2. This baseline serves the static showcase content and, where possible, uses an equivalent configuration for TLS and rate limiting. It provides reference measurements for boot time, memory usage, throughput, latency, and exposed services.
- **HTTP Endpoint:** Port `8088` (bound to localhost)
- **HTTPS Endpoint:** Port `8444` (bound to localhost, utilizing a local self-signed TLS certificate)

### 11.2 Unikraft Environment Setup

Unikraft tooling, including KraftKit and required build dependencies, is installed inside the Ubuntu WSL2 environment. The project explicitly targets the Ubuntu distribution via `wsl -d Ubuntu` to avoid executing instructions in any other default WSL environment.

### 11.3 NGINX Unikernel Build & Deployment

NGINX is configured as a Unikraft application using KraftKit packaging. The build includes only the minimal libraries and drivers required for static HTTPS serving. The resulting bootable unikernel image is executed using QEMU with KVM hardware acceleration.
- **HTTP Endpoint:** Port `8080` (mapped to port 80 inside the unikernel instance)
- **HTTPS Endpoint:** Port `8443` (mapped to port 443 inside the unikernel instance, utilizing a local self-signed TLS certificate)

### 11.4 Hardening Configuration

The unikernel deployment is hardened by:
1.  **Excluding SSH and shells:** The Unikraft build lacks any administrative shell (`/bin/sh`, `/bin/bash`) or remote management daemon, eliminating administrative login vulnerabilities.
2.  **Read-Only Filesystem Mounts:** The static content and configuration files are mounted as read-only systems inside the unikernel to prevent runtime modification and malware persistence.
3.  **Strict Service Isolation:** The unikernel acts as a single-purpose instance that exposes only NGINX to the network stack.

### 11.5 QEMU/KVM Execution

The unikernel image is launched through QEMU using KVM acceleration. Host ports are mapped to unikernel ports using KraftKit's port-forwarding engine, creating a clean network bridging layer.

### 11.6 Demonstration & Self-Detecting Dashboard

To make the evaluation demonstration-ready, the static content served by NGINX includes a dynamic comparison dashboard. The dashboard contains client-side JavaScript (`app.js`) that automatically parses `window.location.port` to detect which server is currently rendering the page:
- **Port 8080/8443:** The page automatically applies a `.unikernel-active` green cybernetic dark-mode theme, displaying "UNIKERNEL ACTIVE" and highlighting the unikernel columns in the security comparison matrix.
- **Port 8088/8444:** The page applies a `.traditional-active` orange/aubergine administration theme, displaying "UBUNTU BASELINE ACTIVE" and highlighting the traditional OS column.
- **Other/Direct File:** The page applies a neutral theme detailing both modes side-by-side with instructions.

This dynamic theme shift enables immediate, visual confirmation of which server is responding, preventing confusion during live project presentations.

### 11.7 Evaluation

Functional, security, and performance tests are executed against both the baseline (ports 8088/8444) and unikernel (ports 8080/8443) deployments under consistent test conditions.


## 12. Environment Verification

Environment validation was performed before proceeding with Unikraft/NGINX integration planning. The checks confirm that the intended Ubuntu WSL2 environment has the required virtualization and networking primitives available.

| Check | Result |
| --- | --- |
| WSL version | Ubuntu is installed as a WSL2 distribution. |
| Ubuntu WSL2 kernel | `6.6.87.2-microsoft-standard-WSL2` |
| Host CPU exposed to WSL2 | AMD Ryzen 3 7320U with `svm` virtualization flag visible in `/proc/cpuinfo`. |
| KVM device | `/dev/kvm` exists as a character device. |
| KVM permissions | `/dev/kvm` is owned by `root:kvm`; user `ramiz` is a member of the `kvm` group. |
| QEMU installation | `qemu-system-x86_64` is installed. |
| QEMU version | QEMU emulator version `8.2.2` from Ubuntu/Debian packaging. |
| QEMU accelerators | QEMU advertises both `tcg` and `kvm`. |
| KVM acceleration smoke test | QEMU starts with `-accel kvm`; the process was terminated by the timeout command, indicating that KVM initialization succeeded. |
| TAP/TUN device | `/dev/net/tun` exists and is writable. |
| TAP/TUN tooling | `ip tuntap` is available. |

The Windows host currently has multiple WSL distributions installed. The default distribution is `AegisMeshEdge`, while the intended project environment is `Ubuntu`. Therefore, project commands should explicitly target Ubuntu:

```powershell
wsl -d Ubuntu
```

or:

```powershell
wsl -d Ubuntu -e bash -lc "<command>"
```

This avoids running setup, build, or benchmark commands in the wrong WSL distribution.

## 13. Benchmarking Methodology

The benchmarking phase compares a traditional Ubuntu + NGINX baseline against the Unikraft + NGINX unikernel deployment. The table below defines the metrics and tools used for evaluation.

| Metric | Tool or Method |
| --- | --- |
| Boot time | Timing scripts, QEMU launch timestamps, baseline service startup timing |
| Memory usage | `free`, `htop`, `vmstat`, QEMU process memory observation |
| CPU utilization | `top`, `vmstat`, `perf` where supported |
| Requests per second | ApacheBench, wrk |
| Throughput | wrk |
| Latency | wrk latency statistics |
| Image size | `du`, `ls -lh` |
| Exposed ports | Nmap |
| Attack surface indicators | Service enumeration, filesystem review, enabled component review |

### 13.1 Test Scenarios

| Scenario | Description |
| --- | --- |
| Static file serving | Serve identical HTML, CSS, and JavaScript files from both deployments. |
| Concurrent requests | Test 100, 500, and 1000 concurrent connections where supported by the host. |
| Resource consumption | Measure CPU and memory use under idle and loaded conditions. |
| Boot time analysis | Compare startup time for Ubuntu-based NGINX and QEMU/KVM unikernel launch. |
| HTTPS handling | Verify TLS connectivity and measure HTTPS request behavior. |
| Rate limiting | Confirm excessive request behavior is limited according to configuration. |

### 13.2 Benchmarking Controls

To improve consistency, benchmarks should be executed under controlled conditions:

- Use the same static web content for both deployments.
- Run tests from the same host environment.
- Repeat each benchmark multiple times and report averages with observed variance.
- Close unrelated high-load applications during benchmark runs.
- Record CPU, memory, WSL version, QEMU version, and NGINX configuration used for each test.
- Treat WSL2-specific networking behavior as part of the experimental context.

### 13.3 Collected Benchmark Results and Analysis

Benchmarking was executed under the controlled conditions described. Below are the collected throughput and latency measurements:

| Target | Deployment | Protocol | Port | Concurrency | Requests/sec | Avg Latency | Transfer/sec | Verification Notes |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| `http://127.0.0.1:8080` | **Unikraft NGINX** | HTTP | 8080 | 100 conns | **921.57** | **112.95 ms** | 1.47 MB/s | 154 read socket errors & 8 timeouts (networking limits) |
| `http://127.0.0.1:8088` | Ubuntu NGINX | HTTP | 8088 | 100 conns | 296.65 | 331.21 ms | 486.98 KB/s | No socket errors reported |
| `https://127.0.0.1:8443` | **Unikraft NGINX** | HTTPS | 8443 | 50 conns | **875.59** | **54.02 ms** | 1.40 MB/s | Verified with local self-signed TLS cert |
| `https://127.0.0.1:8444` | Ubuntu NGINX | HTTPS | 8444 | 50 conns | 289.40 | 170.48 ms | 475.09 KB/s | Verified with local self-signed TLS cert |

#### Performance Visualization

##### 1. Throughput Comparison (Requests per Second)
The Unikraft unikernel is approximately 3x faster in terms of requests processed per second compared to the Ubuntu baseline for both HTTP and HTTPS endpoints.
![Requests Per Second Comparison](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_rps.png)

##### 2. Latency Comparison (Average Latency)
The Unikraft unikernel achieves approximately 3x lower average latency compared to the baseline Ubuntu server, confirming the latency benefits of a minimized runtime architecture.
![Average Latency Comparison](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_latency.png)

## 14. Testing Strategy

### 14.1 Functional Testing

Functional testing will verify that the deployment satisfies core behavior:

- NGINX starts successfully inside the Unikraft image.
- Static files are served correctly.
- HTTPS connections complete successfully.
- Rate limiting behaves according to configuration.
- The server exposes only the intended HTTP/HTTPS service ports.

### 14.2 Security Testing

Security testing will evaluate whether the unikernel deployment reduces exposed services and mutable runtime state:

- Run Nmap scans against the baseline and unikernel deployments.
- Confirm SSH is not present in the unikernel runtime.
- Review enabled Unikraft libraries and drivers.
- Verify read-only filesystem behavior where implemented.
- Compare exposed services and runtime components against the Ubuntu baseline.

### 14.3 Performance Testing

Performance testing will use ApacheBench and wrk to compare:

- Requests per second.
- Average latency.
- Tail latency where supported by the benchmark tool.
- Throughput.
- CPU utilization under load.
- Memory usage at idle and under load.

## 15. Risks and Mitigations

| Risk | Impact | Mitigation |
| --- | --- | --- |
| KVM behavior differs across WSL2 installations | The unikernel may fail to launch with hardware acceleration on some systems. | Verify `/dev/kvm`, QEMU accelerators, user group membership, and Windows virtualization settings before implementation. |
| Unikraft compatibility limitations | NGINX or TLS features may require adaptation. | Use supported Unikraft application examples and tested dependency versions. |
| TLS integration complexity | HTTPS may require additional build or runtime configuration. | Begin with HTTP static serving, then add TLS once base networking is stable. |
| Benchmark inconsistency | Measurements may vary due to WSL2 and host activity. | Repeat tests, control background load, and report environment details. |
| TAP/TUN configuration errors | Network connectivity may fail between host, WSL2, QEMU, and unikernel. | Validate `/dev/net/tun`, use documented QEMU networking patterns, and test incrementally. |
| Read-only filesystem incompatibility | Logging or temporary files may require write access. | Separate immutable content from any required writable runtime path or adjust logging strategy. |

## 16. Deliverables

### 16.1 Software Deliverables

- Configured Unikraft development environment.
- Hardened NGINX unikernel image.
- Static website test content.
- QEMU/KVM launch configuration.
- Benchmark scripts.
- Collected benchmark datasets.

### 16.2 Documentation Deliverables

- Final-year project report.
- System architecture documentation.
- Installation and setup guide.
- Security analysis report.
- Benchmarking report.
- Threat model.
- Future enhancement roadmap.

## 17. Success Criteria

The project will be considered successful if:

- NGINX runs successfully as a Unikraft unikernel.
- The unikernel boots through QEMU/KVM inside Ubuntu on WSL2.
- HTTPS communication functions correctly.
- Static content is served reliably.
- SSH and unnecessary services are absent from the runtime image.
- Read-only filesystem behavior is implemented where feasible.
- Rate limiting is configured and verified.
- Boot time is lower than the Ubuntu baseline.
- Memory usage is lower than the Ubuntu baseline.
- Benchmark data shows measurable security and/or performance improvements.
- Attack surface reduction is demonstrated through service and component comparison.

## 18. Research Contribution

This project contributes to practical research in lightweight secure infrastructure by demonstrating how a web server can be deployed as a specialized unikernel rather than as a process on a general-purpose operating system. It also contributes an accessible local experimentation model using Windows 11, WSL2, Ubuntu, QEMU/KVM, and Unikraft.

The research value lies in the comparative evaluation between a traditional Ubuntu-based NGINX deployment and a hardened Unikraft-based NGINX deployment. The comparison focuses on measurable differences in boot time, memory usage, image size, latency, throughput, exposed services, and runtime attack surface.

## 19. Future Work

Future extensions may include:

- Firecracker microVM support.
- Kubernetes or container-to-unikernel orchestration.
- Automated CI/CD image builds.
- Web Application Firewall integration.
- Dynamic scaling experiments.
- Traffic anomaly detection.
- Broader comparison with containers and microVMs.
- Reproduction on bare-metal Linux and cloud-hosted KVM environments.

## 20. References

- Unikraft. "Concepts." [https://unikraft.org/docs/concepts](https://unikraft.org/docs/concepts)
- Unikraft. "Running unikernels locally." [https://unikraft.org/docs/cli/running](https://unikraft.org/docs/cli/running)
- QEMU Project. "Introduction." [https://www.qemu.org/docs/master/system/introduction.html](https://www.qemu.org/docs/master/system/introduction.html)
- QEMU Wiki. "Features/KVM." [https://wiki.qemu.org/index.php/Features/KVM](https://wiki.qemu.org/index.php/Features/KVM)
- Microsoft Learn. "Troubleshooting Windows Subsystem for Linux." [https://learn.microsoft.com/en-us/windows/wsl/troubleshooting](https://learn.microsoft.com/en-us/windows/wsl/troubleshooting)
- Microsoft Support. "Enable virtualization on Windows." [https://support.microsoft.com/en-us/windows/enable-virtualization-on-windows-c5578302-6e43-4b4b-a449-8ced115f58e1](https://support.microsoft.com/en-us/windows/enable-virtualization-on-windows-c5578302-6e43-4b4b-a449-8ced115f58e1)
- NGINX Documentation. "Technical Specs." [https://docs.nginx.com/nginx/technical-specs/](https://docs.nginx.com/nginx/technical-specs/)
- NGINX Documentation. "Limiting Access to Proxied HTTP Resources." [https://docs.nginx.com/nginx/admin-guide/security-controls/controlling-access-proxied-http/](https://docs.nginx.com/nginx/admin-guide/security-controls/controlling-access-proxied-http/)
- Kuenzer, S., et al. "Unikraft: Fast, Specialized Unikernels the Easy Way." EuroSys 2021. [https://arxiv.org/abs/2104.12721](https://arxiv.org/abs/2104.12721)
