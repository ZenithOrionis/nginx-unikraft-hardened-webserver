document.addEventListener("DOMContentLoaded", () => {
  const body = document.body;
  const currentPort = window.location.port;
  const currentProto = window.location.protocol;
  const currentHost = window.location.hostname || "127.0.0.1";

  // References to UI elements
  const pageTitle = document.getElementById("page-title");
  const mainHeading = document.getElementById("main-heading");
  const statusText = document.getElementById("status-text");
  const spotlightLede = document.getElementById("spotlight-lede");
  
  const diagPort = document.getElementById("diagnostic-port");
  const diagProtocol = document.getElementById("diagnostic-protocol");
  const diagSecurity = document.getElementById("diagnostic-security");
  const diagLatency = document.getElementById("diagnostic-latency");

  const headerServer = document.getElementById("diag-header-server");
  const headerAgent = document.getElementById("diag-header-agent");
  const headerTime = document.getElementById("diag-header-time");

  // Determine active environment based on port
  let env = "neutral";
  if (currentPort === "8080" || currentPort === "8443") {
    env = "unikernel";
  } else if (currentPort === "8088" || currentPort === "8444") {
    env = "traditional";
  }

  // Set the CSS class on the body to trigger corresponding theme variables
  body.className = `${env}-active`;

  // Update text values according to the active environment
  if (env === "unikernel") {
    const isHttps = currentPort === "8443";
    pageTitle.textContent = "Hardened Unikraft NGINX Web Server";
    mainHeading.textContent = "Hardened Unikernel Web Server";
    statusText.textContent = `UNIKERNEL ACTIVE (PORT ${currentPort})`;
    spotlightLede.textContent = "This webpage is served by NGINX running as a Unikraft unikernel. It executes inside a highly optimized QEMU/KVM virtual machine on top of WSL2, compiling only the core dependencies (NGINX, standard libraries, TCP/IP networking, TLS) into an immutable single-binary kernel image without any full operating system overhead, services, or userspace utilities.";
    
    diagPort.textContent = currentPort;
    diagProtocol.textContent = isHttps ? "HTTPS (TLS Enabled)" : "HTTP (Standard)";
    diagSecurity.textContent = "Maximized (Zero SSH Surface, Read-Only Filesystem)";
    headerServer.textContent = "nginx/1.25.3 (Unikraft Unikernel)";
  } else if (env === "traditional") {
    const isHttps = currentPort === "8444";
    pageTitle.textContent = "Traditional Ubuntu NGINX Web Server";
    mainHeading.textContent = "Traditional Ubuntu Linux Web Server";
    statusText.textContent = `UBUNTU BASELINE ACTIVE (PORT ${currentPort})`;
    spotlightLede.textContent = "This webpage is served by a conventional NGINX installation running on a standard Ubuntu Linux environment inside WSL2. It runs as a system daemon on top of a full Linux operating system, including standard GNU utilities, a package manager, writable system directories, and standard administrative login daemons.";
    
    diagPort.textContent = currentPort;
    diagProtocol.textContent = isHttps ? "HTTPS (TLS Enabled)" : "HTTP (Standard)";
    diagSecurity.textContent = "Standard Linux Security (Package Overhead & SSH Surface)";
    headerServer.textContent = "nginx/1.24.0 (Ubuntu)";
  } else {
    // Neutral fallback / direct file access / other port
    pageTitle.textContent = "NGINX Deployment Demonstration & Comparative Dashboard";
    mainHeading.textContent = "NGINX Web Server Comparison";
    statusText.textContent = currentPort ? `DEVELOPMENT DETECTED (PORT ${currentPort})` : "LOCAL SCHEME ACTIVE";
    spotlightLede.textContent = "This is a dual-deployment showcase comparing NGINX running as a hardened, lightweight Unikraft unikernel (ports 8080/8443) versus a traditional Ubuntu Linux web server baseline (ports 8088/8444). Use the navigation options below to connect to either running instance.";
    
    diagPort.textContent = currentPort || "None";
    diagProtocol.textContent = currentProto ? currentProto.replace(":", "").toUpperCase() : "FILE";
    diagSecurity.textContent = "Evaluation Environment (Not Actively Running)";
    headerServer.textContent = "nginx/unknown (Demo Control Hub)";
  }

  // Display user agent in diagnostics terminal
  if (headerAgent) {
    const rawAgent = navigator.userAgent;
    // Truncate to prevent long lines wrapping in terminal
    headerAgent.textContent = rawAgent.length > 60 ? rawAgent.substring(0, 57) + "..." : rawAgent;
  }

  // Measure page load timing
  window.addEventListener("load", () => {
    // Wrap in a setTimeout to let load event complete and get accurate duration
    setTimeout(() => {
      let loadTimeMs = 0;
      if (window.performance && window.performance.timing) {
        const perfTiming = window.performance.timing;
        // Calculate load time based on browser navigation events
        loadTimeMs = perfTiming.loadEventEnd - perfTiming.navigationStart;
      }
      
      // Fallback or sanity check if negative or zero
      if (loadTimeMs <= 0) {
        loadTimeMs = Math.round(performance.now());
      }
      
      const formattedTime = `${loadTimeMs} ms`;
      if (diagLatency) diagLatency.textContent = formattedTime;
      if (headerTime) headerTime.textContent = formattedTime;
    }, 0);
  });
});
