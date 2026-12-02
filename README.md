# 🛡️ Cyber Swiss Army Knife — Sovereign Pentest Fleet & HermesAgent Suite

A declarative, cross-platform penetration testing and AI-assisted security operations suite built on **Nix Flakes**, **HermesAgent**, and **Bubblewrap** sandboxing. Designed around a **Markdown-first** philosophy (`SOUL.md`, `SKILL.md`, and shared memory files), it runs reproducibly across **NixOS**, **Generic Linux**, **macOS (Apple Silicon/Intel)**, **Windows (NixOS-WSL2)**, and **Kubernetes (K3s)**.

---

## 🚀 Key Capabilities

* **Ephemeral PTES DevShells (Stages 1–6):** Hermetic, disposable developer shells (`recon`, `enum`, `vuln`, `exploit`, `post-exploit`, `forensics`, `blue-team`, `purple-team`, `osint`) that never pollute the host OS.
* **Jailed HermesAgent Sandboxing:** Runs local-first AI agents inside unprivileged Linux namespaces (`bwrap` on Linux/WSL) or POSIX sandboxes (macOS) with stage-specific security personas (`Flake/Souls/cyber-*.md`).
* **ISO/IEC 27037 Dual-Custody Evidence Vault:** Implements a 2-of-2 Two-Man Rule (`evidence-vault`) combining Shamir's Secret Sharing (`ssss`), `rage` (Age) public-key encryption, and AES-256-GCM so neither the operator nor the client can unseal captured evidence alone.
* **Agent2Agent (A2A v1.0) & Multi-Format Appliances:** Exports a single declarative NixOS configuration into Live ISOs, Proxmox LXC containers, Docker/OCI images, VirtualBox/VMware/Hyper-V/QCOW2 images, or an instant local QEMU VM.
* **Interactive Multi-OS Playbooks:** Four Jupyter notebooks (`Flake/Notebooks/`) covering step-by-step operations for NixOS, Generic Linux, macOS, and Windows WSL2.

---

## 📁 Repository Structure

* **`Journal.md`** — Development journal detailing the migration to Nix Flakes, jailed DevShells, and HermesAgent.
* **`Architecture.md`** — Plain-language Nix Flake primer and multi-node topology guide.
* **`Troubleshooting-Log.md`** — Verified root-cause engineering fixes for local LLMs, Nix, and K3s.
* **`myst.yml`** — Jupyter Book 2 / MyST configuration for building HTML, Typst PDF, and DOCX documentation.
* **`Flake/`** — Standalone colleague evaluation suite (`flake.nix`, `justfile`, `configuration.nix`, `darwin-configuration.nix`, `wsl-configuration.nix`, `JailedHermes.nix`, `Souls/`, `k8s/`, and `Notebooks/`).
* **`Source-Documents/` & `Documents/`** — Reference manuals, source documents, and raw operational notes.
* **`Skills/` & `Snippets/`** — Structured `SKILL.md` capability runbooks and helper scripts.

---

## 🛠️ Quick Start

### Prerequisites
1. [Nix](https://nixos.org/download/) with Flakes enabled (`experimental-features = nix-command flakes`).
2. [`just`](https://github.com/casey/just) command runner (optional, or invoke `nix develop` directly).

### Launch an Ephemeral Pentest DevShell
```bash
cd Flake

# View all 48 available recipes
just

# Enter a PTES stage shell (e.g., Reconnaissance or Enumeration)
just recon
just enum
just forensics