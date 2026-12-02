# 🛡️ Cyber Swiss Army Knife — Sovereign Pentest Fleet & HermesAgent Suite

A local-first, declarative penetration testing and AI-assisted security operations suite built on **Nix Flakes**, **HermesAgent**, and **Bubblewrap** sandboxing. Designed around a **Markdown-first** philosophy (`SOUL.md`, `SKILL.md`, and shared memory files), it runs reproducibly across **NixOS**, **Generic Linux**, **macOS (Apple Silicon & Intel)**, **Windows 10/11 (NixOS-WSL2)**, and **Kubernetes (K3s)** without polluting the host OS.

---

## 🚀 System Architecture

```mermaid
graph TD
    A[Operator Terminal / Mobile Companion] -->|just recon / enum / forensics| B[Nix Flake Ephemeral DevShell]
    B -->|Bubblewrap / POSIX Sandbox| C[Jailed HermesAgent]
    C -->|Local OpenAI API :11434| D[Local OS Ollama LLMs]
    C -->|Auto-loaded Runbooks & Personas| E[Flake/Souls & Flake/skills]
    C -->|Stdio Tooling| F[Local MCP Servers]
    B -->|2-of-2 Shamir + Rage + AES-256-GCM| G[ISO/IEC 27037 Evidence Vault]
    C -.->|Discovery :9900| H[Agent2Agent A2A v1.0 Gateway]
```

### 1. Core Philosophy
- **Markdown-First Knowledge:** Personas (`SOUL.md`), operational runbooks (`SKILL.md`), and engagement memories live as plain Markdown files—portable, version-controlled, and searchable with standard CLI tools.
- **100% Declarative & Hermetic:** Every security tool, Python library, and system configuration is pinned in `Flake/flake.lock`.
- **Zero Host Contamination:** PTES toolchains run inside disposable Nix `devShells` and unprivileged Linux namespaces (`bwrap` on Linux/WSL) or POSIX sandboxes (macOS).
- **Dual-Custody Forensic Integrity:** Captured artifacts are sealed with a 2-of-2 Two-Man Rule (`evidence-vault`) using Shamir's Secret Sharing (`ssss`), `rage` (Age), and AES-256-GCM so neither the operator nor the client can decrypt evidence alone.

### 2. Infrastructure Stack
- **Package & System Management:** [Nix](https://nixos.org/) with Flakes (`nix-darwin` on macOS, `NixOS-WSL` on Windows, standalone Nix on Ubuntu/Debian/Fedora/Arch).
- **AI Agent Runtime:** [HermesAgent](https://hermes-agent.nousresearch.com/) running in jailed per-stage sandboxes (`~/.cache/jailed-hermes/<stage>/`) with persistent shared memory (`~/.local/share/hermes/memories/`).
- **Local LLMs:** [Ollama](https://ollama.com/) installed natively on the host OS (`http://127.0.0.1:11434/v1`), defaulting to `qwen2.5-coder:7b` with lightweight fallbacks (`qwen2.5-coder:1.5b`, `qwen3.5:0.8b`).
- **MCP Tooling:** Pre-wired local Model Context Protocol servers (`filesystem`, `sequentialthinking`, `memory`, `time`, `nixos`, `kubernetes`, `context7`).
- **Documentation & Playbooks:** [MyST / Jupyter Book](https://mystmd.org/) with Typst PDF and DOCX exports, plus four interactive OS-specific Jupyter playbooks.

---

## 📁 Repository Structure

- **`Journal.md`** — Development journal detailing the transition to Nix Flakes, jailed DevShells, HermesAgent, and the Dual-Custody Evidence Vault.
- **`Architecture.md`** — Plain-language Nix Flake primer and multi-node fleet topology guide.
- **`Troubleshooting-Log.md`** — Verified root-cause engineering fixes for local LLM VRAM sizing, Nix, and K3s.
- **`myst.yml` & `exports/`** — MyST configuration and compiled documentation (`exports/Journal.pdf`, `exports/Journal.docx`).
- **`Flake/`** — Standalone penetration testing suite:
  - `flake.nix` / `flake.lock` — Pinned multi-OS configurations, PTES DevShells, and appliance image builders (ISO, LXC, Docker, OVA, VMDK, VHDX, QCOW2).
  - `justfile` — Unified command-line interface (48+ recipes for DevShells, OS builds, Ollama setup, Kubernetes, and Evidence Vault).
  - `hermes-config.yaml` & `JailedHermes.nix` — Local Ollama configuration, MCP servers, and Bubblewrap/POSIX sandboxing.
  - `Souls/` & `skills/` — PTES-aligned security personas (`cyber-*.md`) and `SKILL.md` runbooks.
  - `Notebooks/` — Four interactive Jupyter Operations Playbooks (NixOS, Generic Linux, macOS, Windows WSL2).
  - `k8s/` — Declarative Kubernetes manifests for PTES Stages 1–6.
- **`Documents/`** — Hardware schematics, mechanical drawings, and assembly references for the physical CyberSwiss Army Knife device.
- **`Source-Documents/` & `Documentation/`** — Product briefs, reference manuals, and operational notes.
- **`Snippets/`** — Standalone Python utility scripts.

---

## 🛠️ Getting Started

### Prerequisites
1. **Nix** with Flakes enabled (`experimental-features = nix-command flakes`).
2. **`just`** command runner (optional—all recipes can also be run directly via `nix develop`).
3. **Ollama** installed locally on your OS.

### 1. Install & Provision Local Ollama
```bash
cd Flake

# Install Ollama natively for your OS (macOS, Linux, NixOS, or WSL2)
just ollama-install

# Pull the default coding/security model (or qwen2.5-coder:1.5b for lower-RAM laptops)
just ollama-pull qwen2.5-coder:7b

# Verify Ollama is reachable on [http://127.0.0.1:11434](http://127.0.0.1:11434)
just ollama-status
```

### 2. Launch an Ephemeral PTES DevShell
```bash
# List all available recipes
just

# Enter a sandboxed PTES stage environment
just recon          # Stage 1: Passive Recon & OSINT
just enum           # Stage 2: Active Scanning & Enumeration
just vuln           # Stage 3: Vulnerability Assessment
just exploit        # Stage 4: Controlled Exploitation & PoC Prototyping
just post-exploit   # Stage 5: Post-Exploitation & Lateral Mapping
just forensics      # Stage 6: Digital Forensics & Evidence Vault
just blue-team      # Defensive Auditing & Log Analysis
just purple-team    # Adversary Emulation & Detection Engineering
just osint          # Deep OSINT Footprinting
```

### 3. Open the Interactive OS Playbooks
```bash
# Launch JupyterLab with all 4 OS-specific playbooks
just lab
```

### 4. Build the Documentation (HTML, Typst PDF & DOCX)
From the repository root:
```bash
myst build --all
```
