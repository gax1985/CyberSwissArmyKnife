# 🛡️ Sovereign Pentest Fleet & HermesAgent Colleague Evaluation Suite

A comprehensive, standalone, multi-platform Nix Flake designed for colleagues to test, evaluate, and operate the Sovereign Penetration Testing Fleet, Jailed HermesAgent personas, and Dual-Custody Evidence Vault environment across:
- **Bare Metal / VMs / ISO / Hypervisors** (Native NixOS Image Engine)
- **Generic Linux Distributions** (Ubuntu, Debian, Fedora, Arch Linux via isolated Nix store)
- **Windows 10/11** (NixOS-WSL2 & Windows Terminal)
- **macOS Apple Silicon (M1-M4) & Intel** (nix-darwin)
- **Kubernetes / K3s** (Specialized PTES Stages 1–6 Pods & Services)
- **Interactive Jupyter Playbooks** (Dedicated executable operational notebooks for each OS)
- **Ephemeral Sandboxed DevShells** (Bubblewrap, Zellij HUD, Shared Memory Nexus)

---

## 📚 Interactive Jupyter Operations Playbooks

The repository includes 4 interactive Jupyter notebooks in [`Notebooks/`](file:///home/hashimoto/Documents/HermesAgentDevJournal/Flake/Notebooks) providing step-by-step commands and architectural walkthroughs for each target operating system:

| Playbook | Target Environment | Launch Recipe | Key Topics Covered |
| :--- | :--- | :--- | :--- |
| **[`01_NixOS_Operations_Playbook.ipynb`](file:///home/hashimoto/Documents/HermesAgentDevJournal/Flake/Notebooks/01_NixOS_Operations_Playbook.ipynb)** | Native NixOS (ThinkPad, Proxmox, Baremetal, ISO) | `just notebook-nixos` | System builds, live switching, bubblewrap namespaces, ISO generation, evidence vault, A2A gateway |
| **[`02_Linux_Generic_Operations_Playbook.ipynb`](file:///home/hashimoto/Documents/HermesAgentDevJournal/Flake/Notebooks/02_Linux_Generic_Operations_Playbook.ipynb)** | Ubuntu, Debian, Fedora, Arch, Rocky Linux | `just notebook-linux` | Isolated Nix store without root, zero package manager pollution, docker images, k8s PTES pods |
| **[`03_MacOS_Darwin_Playbook.ipynb`](file:///home/hashimoto/Documents/HermesAgentDevJournal/Flake/Notebooks/03_MacOS_Darwin_Playbook.ipynb)** | macOS (Apple Silicon M1-M4 & Intel, nix-darwin) | `just notebook-darwin` | APFS firmlinks, darwin-rebuild, POSIX sandboxing, Homebrew coexistence, raw socket scanning |
| **[`04_Windows_WSL_Operations_Playbook.ipynb`](file:///home/hashimoto/Documents/HermesAgentDevJournal/Flake/Notebooks/04_Windows_WSL_Operations_Playbook.ipynb)** | Windows 10/11 (NixOS-WSL2) | `just notebook-wsl` | Hyper-V kernel namespaces, Windows interop (`/mnt/c`), VSCodium WSL integration, disk compaction |

### To Launch JupyterLab or Classic Notebooks:
```bash
# Launch JupyterLab loaded with the playbooks
just lab

# Or launch classic Jupyter Notebook
just notebooks
```

---

## 🚀 Quick Start (Pick Your Environment)

### 1. Ephemeral Jailed Hermes DevShells (Instant, Zero Install)
Launch an isolated terminal sandbox tailored to specific penetration testing methodologies:

```bash
# General Jailed Hermes Agent DevShell
just dev

# Or launch specific PTES methodology stages:
just recon        # Stage 1: Passive Reconnaissance & OSINT (whois, dnsutils)
just enum         # Stage 2: Active Scanning & Enumeration (nmap, socat, netcat)
just vuln         # Stage 3: Vulnerability Analysis & CVE Prioritization
just exploit      # Stage 4: Controlled Exploitation & PoC Verification
just post-exploit # Stage 5: Post-Exploitation & Lateral Movement
just forensics    # Stage 6: Digital Forensics & Dual-Custody Evidence Vault (rage, ssss)
just blue-team    # Blue Team Defense: Log analysis & detection engineering
just purple-team  # Purple Team: Adversary emulation & attack simulation
just osint        # Cyber OSINT: Deep public web intelligence
```
*Inside any shell, type `jailed-hermes` to interact with the sandboxed agent, or `hermes-workspace` to launch the multi-pane Zellij IDE (Editor + Jailed Agent + Terminal).*

---

### 2. Multi-Platform OS Deployments

| Target Platform | Command | Output / Action |
| :--- | :--- | :--- |
| **Native NixOS Build** | `just build-nixos` | Compiles full system closure in `./result` |
| **Native NixOS Switch**| `just switch-nixos` | Activates configuration immediately (`sudo nixos-rebuild switch`) |
| **Live Bootable ISO** | `just build-iso` | `result/iso/*.iso` (Bare metal USB, Proxmox, VMware) |
| **Windows 10/11 (WSL2)** | `just build-wsl` | Builds native NixOS-WSL2 system closure |
| **Windows WSL Switch** | `just switch-wsl` | Activates configuration inside NixOS-WSL |
| **macOS (Apple Silicon)**| `just build-darwin` | Native Apple Silicon (`aarch64-darwin`) system closure |
| **macOS Switch** | `just switch-darwin` | Activates configuration via `darwin-rebuild switch` |
| **Proxmox LXC Appliance** | `just build-lxc` | `result/tarball/*.tar.xz` for `pct create` |
| **Docker / Podman Image** | `just build-docker` | OCI container archive (`docker load < result`) |
| **VirtualBox Appliance** | `just build-vbox` | `result/*.ova` (`File -> Import Appliance`) |
| **VMware Workstation/ESXi**| `just build-vmware` | `result/*.vmdk` virtual disk |
| **Microsoft Hyper-V** | `just build-hyperv` | `result/*.vhdx` virtual disk |
| **QEMU / KVM QCOW2** | `just build-qcow` | `result/*.qcow2` virtual disk |
| **Instant Local Test VM** | `just run-vm` | Runs in-memory interactive QEMU test VM |

---

### 3. Kubernetes / K3s Multi-Stage Penetration Testing Fleet
For teams running Kubernetes clusters (K3s, Minikube, EKS, Talos):

```bash
# Deploy all PTES Stage Pods (Recon, Scanning, Vuln, Exploit, Lateral, Vault):
just k8s-apply

# Inspect running stage pods and NodePort endpoints:
just k8s-status

# Stream real-time logs from a specific stage pod:
just k8s-logs stage1-recon
just k8s-logs stage2-scanning
just k8s-logs stage6-reporting

# Open an interactive shell inside a stage pod:
just k8s-shell stage2-scanning

# Teardown Kubernetes deployments:
just k8s-delete
```

#### NodePort Port Map:
- **Stage 1 (Recon & OSINT)**: Port `30991` (`/.well-known/agent-card.json`)
- **Stage 2 (Scanning & Enumeration)**: Port `30992` (`NET_RAW` / `NET_ADMIN` enabled)
- **Stage 3 (Vulnerability Analysis)**: Port `30993`
- **Stage 4 (Exploitation & Verification)**: Port `30994`
- **Stage 5 (Lateral Movement)**: Port `30995`
- **Stage 6 (Evidence Vault & Syncthing)**: Port `30996` (A2A Gateway) & `30834` (Syncthing Web GUI)

---

## 🔑 Default Credentials & Services

- **User**: `colleague`
- **Password**: `hermes-pentest` (Passwordless sudo enabled)
- **Syncthing Web UI**: `http://<IP>:8384` (NodePort `30834`)
- **Agent2Agent Gateway**: `http://<IP>:9900/.well-known/agent-card.json`
- **Evidence Vault CLI**: `evidence-vault`

---

## 🔒 The Dual-Custody Forensic Evidence Vault (Two-Man Rule)

### Why Dual-Custody? (ISO/IEC 27037 Compliance)
When collecting sensitive client data during an engagement (proof-of-concept database dumps, tokens, network scans), storing unencrypted evidence poses severe liability.

The `evidence-vault` CLI implements a **2-of-2 Shamir Secret Sharing + Age threshold encryption scheme**:
- A random 256-bit AES master key is generated in volatile RAM.
- The master key is split into **2 shares**:
  - **Share 1** is encrypted to the **Operator's Public Key** (stored on the operator's phone).
  - **Share 2** is encrypted to the **Client's Public Key** (held by the client's CISO or Security Officer).
- The evidence payload is encrypted with the master key using AES-256-GCM.
- Both encrypted shares and ciphertext are bundled into `<filename>.vault` in `/var/lib/syncthing/evidence/`.
- **Syncthing** replicates the vault file to the operator's phone over WireGuard.
- **Result:** Neither party can decrypt the evidence unilaterally. During debriefing, both parties provide their keys to decrypt the findings in real-time.

### Quick Workflow:
```bash
# 1. Capture evidence in plaintext (Demo Mode):
evidence-vault capture findings.txt

# 2. Seal evidence under dual-custody (Production Mode):
evidence-vault seal secret_db.dump operator.pub client_ciso.pub

# 3. Unseal in dual-presence with client security team:
evidence-vault unseal secret_db.dump_<timestamp>.vault operator.key client_ciso.key restored.dump
```
