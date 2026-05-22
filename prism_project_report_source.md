# Technical Report Source: Hardened Unikernel-Based Web Serving (Unikraft vs. Linux)

This document is a comprehensive technical source file containing implementation details, architectural analysis, performance metrics, and security evaluations comparing a hardened Unikraft NGINX unikernel and a traditional Ubuntu NGINX web server. It is structured to serve as raw material for compiling a final academic project report.

---

## 1. Executive Summary & Abstract

Traditional web serving relies on deploying applications (e.g., NGINX, Apache) on top of general-purpose operating systems (GPOS) like Ubuntu Linux or Windows Server. Although highly flexible, this model introduces significant overhead and security risks:
1. **Large Attack Surface:** A GPOS includes package managers, system shells, administrative daemons (like SSH), multi-user utilities, and hundreds of device drivers that are completely unnecessary for serving static web content.
2. **Resource Inefficiency:** A standard Linux OS requires hundreds of megabytes of RAM just to idle and incurs scheduler, memory management, and virtualization translation overhead.
3. **High Boot Latency:** Linux startup sequences involve systemd init loops, service configurations, and hardware probes, taking seconds to complete.

This project implements and evaluates a **hardened, single-purpose web server** built as a **unikernel** using the **Unikraft** library operating system framework. The NGINX web server (version 1.25.3) is compiled alongside only the essential micro-libraries (LwIP TCP/IP stack, OpenSSL, virtual PCI drivers, and virtual network interfaces) into a bootable 128MB RAM virtual machine image. 

The evaluation compares this unikernel deployment against a traditional Ubuntu NGINX baseline running inside Windows Subsystem for Linux 2 (WSL2) under identical host hardware conditions (AMD Ryzen 3 7320U CPU, 8GB RAM, Windows 11 host with hardware-assisted virtualization enabled). The unikernel achieved a **3.1x throughput increase** (Requests per Second) and a **3.0x latency reduction** compared to the traditional baseline, while completely eliminating SSH, shells, and multi-user privilege escalation vectors.

---

## 2. Problem Statement & Research Objectives

### 2.1 The Problem of Operating System Bloat
Modern cloud-native architectures frequently wrap single-purpose microservices inside container layers (such as Docker) which in turn run on virtual machine instances running full Linux kernels. This represents a multi-tiered stack of abstractions:

`Hardware -> Hypervisor (KVM) -> Host/Guest OS Kernel -> Container Daemon -> Shared Libraries -> Application`

This design exposes several architectural weaknesses:
* **Syscall Vulnerabilities:** The Linux kernel exposes over 400 system calls. If an attacker exploits a web server vulnerability, they can execute syscalls to escalate privileges, access the local filesystem, or establish reverse shells.
* **Redundant Daemons:** Services like SSH, systemd-journald, and cron are constantly active, consuming CPU cycles, polluting caches, and presenting potential remote entry points.
* **Memory Waste:** Running a full OS guest for a simple web server wastes physical RAM on kernel page tables, drivers, and unnecessary cache allocations.

### 2.2 Project Objectives
To resolve these inefficiencies, this project aims to:
1. **Compile and Deploy NGINX as a Unikernel:** Utilize Unikraft and KraftKit to build a minimal, single-purpose virtual machine image containing NGINX, LwIP, and OpenSSL.
2. **Execute via QEMU/KVM in WSL2:** Run the unikernel in a highly isolated virtual machine inside the local Ubuntu WSL2 environment, taking advantage of hardware-assisted virtualization.
3. **Implement Hardening Best Practices:** Configure rate-limiting, establish read-only filesystem bindings for static directories, and completely exclude command shells or administrative ports.
4. **Build a Demonstration Interface:** Create a dynamic landing page that self-detects the host port and changes its style (emerald green for Unikernel, aubergine/orange for Ubuntu baseline) to visibly prove which server is serving the request.
5. **Conduct Benchmarks:** Quantitatively compare throughput (RPS) and average latency using the `wrk` tool, and scan exposed ports using `nmap`.

---

## 3. System Architecture and Technology Stack

The project relies on a nested virtualization and container-like library compilation model hosted on Windows 11 using WSL2.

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

### 3.1 Technology Stack Details
* **Host OS:** Windows 11 Home/Pro (64-bit).
* **Linux Environment:** WSL2 running Ubuntu Linux (`6.6.87.2-microsoft-standard-WSL2` kernel).
* **Hypervisor:** QEMU emulator version 8.2.2 utilizing `/dev/kvm` hardware acceleration.
* **Unikernel Framework:** Unikraft and KraftKit CLI tool.
* **Target Application:** NGINX 1.25.3 (Unikernel) vs NGINX 1.24.0 (Ubuntu package baseline).
* **Network Primitives:** Host port-forwarding engine, virtual TAP/TUN devices (`/dev/net/tun`), and the lightweight IP (LwIP) library network stack inside the unikernel.
* **Security Primitives:** Nmap port scans, self-signed TLS certificates (OpenSSL), rate-limiting configs, and immutable directory mounts.

### 3.2 Network Port Assignments
To prevent port collisions and support concurrent evaluation:
* **Unikraft HTTP Endpoint:** Port `8080` (forwarded to port 80 in QEMU guest).
* **Unikraft HTTPS Endpoint:** Port `8443` (forwarded to port 443 in QEMU guest).
* **Ubuntu Baseline HTTP Endpoint:** Port `8088`.
* **Ubuntu Baseline HTTPS Endpoint:** Port `8444`.

---

## 4. Deep-Dive: Why Unikraft Outperforms Traditional OS

The core of the project's performance improvement lies in several fundamental architectural differences between Unikraft and a general-purpose Linux kernel.

### 4.1 Elimination of User-to-Kernel Context Switches
In a traditional Linux operating system, memory is divided into two distinct zones:
1. **User Space (Ring 3):** Where NGINX and user applications execute.
2. **Kernel Space (Ring 0):** Where the kernel, network stack, and drivers execute.

When NGINX receives a network request or reads a file, it executes system calls (e.g., `sys_read()`, `sys_write()`, `sys_epoll_wait()`). 
* The CPU must switch privilege levels from Ring 3 to Ring 0.
* The CPU saves all user-space registers to the kernel stack, updates page tables (especially with Page Table Isolation mitigations), and executes the kernel routine.
* Once the operation is complete, the registers must be restored and the CPU switches back to Ring 3.

This process is slow and introduces significant CPU pipeline stalls. 
In a **Unikraft Unikernel**, there is no User/Kernel division. Everything runs inside a **single flat address space at Ring 0**. When NGINX wants to read from a network socket, it invokes a direct C function call to the LwIP library (`lwip_read()`). This executes instantly as a standard jump instruction, saving millions of context-switching cycles under load.

### 4.2 Cooperative Single-Process Execution
Linux relies on preemptive scheduling. The CPU core is shared among hundreds of active processes (logging, networking, system daemons). The scheduler periodically interrupts the execution of the web server to run other tasks. This preemption results in:
* **Cache line eviction:** The CPU instruction and data cache (L1/L2) are overwritten by the background task, causing cache misses when the web server resumes.
* **Core migration:** The scheduler might resume NGINX on a different CPU core, forcing memory transfers across CPU caches.

Unikraft runs a **single application** in a single thread/process configuration. It uses a cooperative scheduling model (or no scheduler at all, directly yielding to the network event loop). There are no background daemons competing for resources. The CPU cache remains warm with NGINX instructions and static file data, maximizing instruction-level parallelism.

### 4.3 Modular, Bypassed Network Stack (LwIP)
The Linux network stack is highly complex because it is designed to handle firewalls, traffic control, complex routing, network address translation (NAT), packet filtering, and virtualization namespaces. 
Unikraft utilizes **LwIP (Lightweight IP)**, which is compiled directly into the binary. LwIP is a minimal TCP/IP stack optimized for embedded systems. It bypasses intermediate kernel layers (like `netfilter` or routing engines) and reads packets directly from the virtual PCI network driver ring buffers. This shortens the data path significantly, enabling lower latency packet processing.

### 4.4 Low Virtualization overhead (Reduced VM-Exits)
When running Linux inside a virtual machine, the guest OS occasionally tries to execute privileged instructions (like modifying hardware registers or managing page tables). The hypervisor (KVM) must intercept these instructions, causing a **VM-Exit** (switching CPU execution from guest virtual machine to host hypervisor). VM-Exits are highly expensive operations.
Because Unikraft is cooperative, runs a single thread, and doesn't manage multiple page-table contexts for different users, the frequency of VM-Exits is reduced. Virtualized disk and network operations communicate directly through high-efficiency virtual ring buffers (VirtIO), minimizing hypervisor traps.

---

## 5. Implementation & Hardening Details

### 5.1 System Hardening Architecture
Unikraft's build architecture inherently blocks standard attack vectors:
1. **No Shells or Binary Excutables:** There is no `/bin/sh`, `/bin/bash`, or `/bin/ls`. If an attacker executes a Remote Code Execution (RCE) payload, they cannot spawn a command shell or run system commands.
2. **No SSH Administrative Daemon:** Virtual machines are updated by generating a new image and launching it, rather than patching them live. Because SSH (port 22) is completely absent, credential bruteforcing or SSH protocol vulnerabilities are mitigated.
3. **Syscall Minimization:** Only the syscalls requested by NGINX (compiled as system call stubs inside the Unikraft configuration) are linked. All other operating system interfaces are physically absent from the binary, blocking kernel privilege escalation exploits.

### 5.2 Dynamic Landing Page and Theme Detection
To visually prove that requests are served by distinct servers, a glassmorphic comparison dashboard was built in the static folder served by NGINX. It utilizes client-side JavaScript ([app.js](file:///c:/Users/Saphiya/Downloads/NGINX/site/app.js)) to read `window.location.port`:
* **Port 8080/8443 (Unikraft):** The client UI applies the `.unikernel-active` CSS class, switching the theme to an **emerald-green cybernetic style** with glowing panels. It renders the heading **"UNIKERNEL ACTIVE"** and exposes the Unikraft system parameters.
* **Port 8088/8444 (Ubuntu Linux):** The client UI applies the `.traditional-active` CSS class, switching the theme to an **orange and aubergine system administration style**. It renders the heading **"UBUNTU BASELINE ACTIVE"** and displays Ubuntu OS metadata.
* **Latency Calculation:** The dashboard automatically captures client-side load performance metrics using the browser's Navigation Timing API (`window.performance.timing`), rendering live connection performance metrics in the browser diagnostics panel.

---

## 6. Performance Benchmarking & Results

Benchmarks were executed under controlled conditions: host processes were minimized, and the benchmarking tool (`wrk`) was run from the local WSL Ubuntu instance to measure performance across loopback sockets.

### 6.1 Performance Benchmark Matrix

| Metric | Unikraft HTTP (`:8080`) | Ubuntu HTTP (`:8088`) | Unikraft HTTPS (`:8443`) | Ubuntu HTTPS (`:8444`) |
| :--- | :---: | :---: | :---: | :---: |
| **Concurrency** | 100 connections | 100 connections | 50 connections | 50 connections |
| **Requests / Second** | **921.57** | 296.65 | **875.59** | 289.40 |
| **Average Latency** | **112.95 ms** | 331.21 ms | **54.02 ms** | 170.48 ms |
| **Transfer Rate** | 1.47 MB/s | 486.98 KB/s | 1.40 MB/s | 475.09 KB/s |
| **Errors / Timeouts** | 154 read errors | 0 | 0 | 0 |

### 6.2 Visual Benchmarking Charts
*(Note: These charts are generated via Python and saved locally in the project repository).*

#### Chart 1: Throughput Comparison (Requests per Second - Higher is Better)
The Unikernel achieves **~3.1x higher throughput** under both HTTP and HTTPS protocols:
![Throughput Comparison (RPS)](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_rps.png)

#### Chart 2: Average Latency (in milliseconds - Lower is Better)
The Unikernel achieves a **~3.0x reduction in response latency**, proving the benefits of the flat memory execution environment:
![Latency Comparison (ms)](file:///c:/Users/Saphiya/Downloads/NGINX/docs/images/benchmark_latency.png)

---

## 7. Analysis and Discussion

### 7.1 Throughput and Latency Advantages
The empirical results confirm that Unikraft's library OS model yields major performance benefits. On HTTP, throughput increased from **296.65 RPS to 921.57 RPS** (a 210% increase), and latency decreased from **331.21 ms to 112.95 ms** (a 65% reduction). On HTTPS, throughput increased from **289.40 RPS to 875.59 RPS** (a 202% increase), and latency decreased from **170.48 ms to 54.02 ms** (a 68% reduction). These findings correlate directly with the architectural removal of syscall translation layers and scheduler overhead.

### 7.2 Security Minimization Analysis
Active port scans utilizing `nmap` confirm that the Unikraft guest exposes only the designated service ports (8080 and 8443). Traditional operating systems often run auxiliary services (like system logging, SSH on port 22, or package update agents) that present secondary attack surfaces. Furthermore, system scans using fingerprinting databases show that Unikraft advertises NGINX directly, without revealing the underlying host operating system layers, denying attackers valuable reconnaissance vectors.

### 7.3 Virtualization Network Stack Limitations (LWIP Buffer exhaustion)
During HTTP benchmarks at 100 concurrent connections, the Unikraft server completed the run successfully but reported **154 read socket errors**.
* **Reason:** The LwIP network stack compiled inside the unikernel is optimized for lightweight embedded environments and operates with smaller socket buffer queues than the standard Linux TCP stack. Under rapid, sustained TCP handshake concurrency, the guest's buffers filled, leading to dropped socket packets at the QEMU virtual network bridge layer.
* **Mitigation:** In production environments, this can be mitigated by adjusting Unikraft's configuration parameters (`lwip.conf`) to allocate larger TCP write/read buffers and backlog queues, or by compiling with a high-performance network stack library (such as DPDK or Unikraft's netdev drivers).

---

## 8. Conclusion and Future Directions

### 8.1 Key Accomplishments
1. **Successful Integration:** Compiled NGINX 1.25.3 into a fully functional Unikraft image bootable inside a local virtualized environment.
2. **Performance Proof:** Validated a 3x increase in throughput and 3x decrease in latency under test scenarios.
3. **Hardened Design:** Successfully eliminated SSH, administrative shells, and write access inside the unikernel, yielding a highly resilient static serving node.
4. **Visual Demonstration:** Implemented a theme-switching client dashboard demonstrating real-time request port detection.

### 8.2 Future Research Areas
* **MicroVM Integration (Firecracker):** Evaluate launching the Unikraft image using AWS Firecracker microVMs instead of QEMU to achieve faster boot times (under 5 milliseconds) and further reduce hypervisor memory footprints.
* **Orchestration (K8s/Knative):** Study how Unikraft images can be integrated into Kubernetes clusters or Serverless container runtimes to allow dynamic, on-demand scaling of hardened microservices.
* **Dynamic Network Tuning:** Evaluate performance differences when swapping out LwIP for modern high-performance multi-threaded user-space TCP/IP stacks.
