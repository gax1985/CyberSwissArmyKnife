# CyberSwiss Army Knife’s Development Journal

**By Mohammad Al Jokhadar**

---

The **CyberSwiss Army Knife** is a penetration testing device that is used in conjunction with the penetration tester’s mobile device. The device itself is a miniature computer with limited processing capabilities. The main idea is to use the ever-developing computing power of modern Android and iOS/iPadOS devices to act as the device’s brain.

---

## System Architecture

### The Nix Package Manager

Most traditional Linux distributions and macOS systems have an imperative nature for the user to interact with them. Commands such as `apt install`, `brew install`, or `pip install` are classic examples of that nature. It is true that the user can write Bash scripts to achieve a sense of automation, where a series of imperative commands are run to achieve the user’s desired result. With this project, the Nix package manager and its Flakes feature provide a different way of doing things—namely, bringing into reality a desired result through `.nix` files specifying it.

The Nix package manager provides the following features:

- It runs on all known operating systems (Linux distributions and macOS both have official support, with Microsoft Windows being supported via the rendition made for the Windows Subsystem for Linux feature via NixOS-WSL).
- Version pinning (if we have a project written for Python 3.12, we can pinpoint the exact version we require).
- A vast library of packages to choose from.
- The Flakes feature provides niceties, such as specifying Flake Outputs to be a VMware virtual machine, Oracle VirtualBox virtual machine, Docker container, LXC container, or—in the case of a NixOS system—an installer ISO.

### The Nix Flake

A Nix flake file is composed of multiple parts:

#### Inputs
Different version-pinned sources of the user’s applications and packages are declared here. Commonly, the `nixpkgs` input defines the version of `nixpkgs` to use. Inputs can be GitHub repositories, Git repositories, and so on. Other inputs we are using are:

- **`nix-darwin`:** Made for macOS users.
- **`home-manager`:** Made for providing greater control over operating systems in a declarative fashion.
- **`agenix`:** A useful library for encrypting and decrypting secrets by using the user’s SSH private/public key pairs.

#### Outputs
This is the section where we specify the desired results, such as a VMware virtual machine, VirtualBox virtual machine, and so on.

#### Modules
These are references to modules located on an input specified earlier in the `inputs` section. They are also available in a manner customized by the user, and imported during the rebuilding process if specified directly as a file name (`./Module.nix`), or auto-imported en masse via specifying `./Folder/.` where the modules are located.

#### Rebuilding Process
When a flake output is being rebuilt, the Nix code is evaluated, and any derivations specified for that output get built with the results going to the `/nix/store/` folder (which appears as a separate partition on Linux and macOS systems).

---

## Development Log

Most of the work was done on my personal NixOS repository. The latter was built from scratch from the start, and I decided to try out vibe-coding with Google Antigravity to achieve personal and professional goals involving the establishment of declarative HermesAgent instances allowing their usage for self-learning, cybersecurity operations, and agile development coaching.

### Aug 20 – Sept 19, 2026 — From Langflow to HermesAgent

The first part of the automation plan was to create a workflow in which `SKILL.md` files would be created from the ingestion of study notes stored in different file types, such as Markdown files, PDF files, Microsoft Word documents, and so on. To clarify what a `SKILL.md` file is, it is a Markdown file created to teach AI agents how to do things.

The creators of Langflow issued an update that had catastrophic changes for a major part of the workflow, which is the Directory Watcher object. The object was declared as a Legacy object, which led me to expect that it will be taken out of circulation shortly. Langflow is a visual editor for AI workflows, and since a huge portion of the plan lies in the examination of the contents of a folder, this threatened the foundation of trust in this AI workflow editor, as important functionalities being offered by the application could go obsolete in one update.

The decision was made to find alternatives. After researching AI agents extensively, I learned about HermesAgent, and how its developers have made a very welcome feature a part of its core functionalities: automated skill creation. Furthermore, since Langflow had a high cost in terms of RAM consumption due to the requirement of an underlying database, this was a major step in the right direction. It is possible to configure HermesAgent to use a database, but it does not use one by default—it relies on Markdown files to store its memory.

Furthermore, the Nix/NixOS-based renditions of HermesAgent have a few beneficial features, such as running as a systemd service on NixOS, running on Linux distributions with Nix via the Home Manager library, and the NixOS container mode, which creates a separate container to be used by HermesAgent for separating it from the host.

Other steps were taken to wipe out the storage space taken by the formerly used Langflow as part of the usual storage space cleanup workflows. The result was the reclamation of 10–15+ GB of storage.

A major cause of concern was the discovery of underlying SQLite databases that HermesAgents use under the hood. While they use Markdown files to handle memory, the agent’s concept of the user, the persona of the agent, and the skills they can accomplish, they do rely on the mentioned databases located in `~/.hermes` or `/var/lib/hermes/.hermes`. They consist of the following:

- **`state.db`:** The core runtime database used for storing conversation sessions, message history, and searchable full-text tables.
- **`cron/executions.db`:** Stores data involving chronological job executions.
- **`kanban.db` & `kanban/boards/<boardname>/kanban.db`:** Stores data pertaining to the Kanban boards feature in HermesAgent (which provides a multi-agent/persona panel that works on tasks in a panel-of-judges way, where tasks are worked on and evaluated for completion). It includes the task cards, the Kanban boards themselves, and worker dispatch states.
- **`projects.db` & `response_store.db`:** Stores structured project metadata and cached/tracked responses.

Another realization involved the utilization of Syncthing to keep files synced across the different HermesAgents. The databases, when opened, operate in Write-Ahead Logging (WAL) mode. Since there are multiple moving parts in a HermesAgent—including its command-line interface, HermesDesktop, and the host gateway—they need to be able to read and write simultaneously. Because Syncthing can have different sync timing across different nodes, syncing active databases leads to database corruption. The decision was made to keep each HermesAgent database local by excluding the database files in both `.stignore` and `.gitignore`, keeping them safe and sound.

### Sept 22 – 30, 2026 — Jailed Hermes DevShells

The biggest design decision thus far is to intermarry inherent features provided by Nix/NixOS-based systems and the functionality of HermesAgents. Nix Flakes have a wonderful feature named DevShells, which may be familiar as a term to users of Microsoft Windows as DevHome, or to instances where a Python developer would use `venv` or `uv` developer shell tools. Like the Nix Flake-based DevShell, these Python tools allow you to indicate which Python libraries are available to the developer, and which versions of these libraries should be pinned. Nix Flakes provide that and more, where conditional scripting can be applied. A most helpful tool in the Nix repertoire is `direnv`, where by merely entering a folder, actions can be programmed by the developer to take place—such as updating the Flake’s inputs so they use the latest versions of all pinned packages.

Packaging HermesAgents in a DevShell permits them to work in a jailed, wipeable instance whenever garbage collection steps are run automatically on a chronological schedule or upon the user’s demand.

Under the hood, this provides an alternative to bloated HermesAgent instances aimed toward every type of activity, holding an abundance of skills, memory, and Model Context Protocols (MCP). The latter gives HermesAgents real-world data packaged in a stable manner as an industry standard. Each jailed HermesAgent instance has its own `SOUL.md`, skills, and shared memories across them if needed. Since these DevShells are used in a penetration testing setting, having a shared memory is essential to keep track of progress. Because the data is wipeable at any time when necessary, this brings a golden opportunity for consolidating both absolute privacy and shared knowledge.

To simplify things further, the `just` tool was used to provide an easier method for running long-winded commands via shorter commands. This is similar to creating aliases in a terminal shell’s configuration/profile file for popular commands to lessen the amount of typing required. This depends on creating a `justfile`, which in its current rendition has the following contents:

#### `Flake/justfile`

```makefile
# ==============================================================================
# Sovereign Pentest Fleet & HermesAgent Colleague Evaluation Suite: Unified Justfile
# ==============================================================================
# This Justfile provides a single command-line interface for the entire multi-OS,
# multi-cloud, and multi-format penetration testing fleet.
#
# Supported Operational Environments:
# 1. Native NixOS (workstation baremetal, Proxmox VE KVM, Live ISO, Appliances)
# 2. Generic Linux (Ubuntu, Debian, Fedora, Arch Linux via standalone Nix store)
# 3. macOS (Apple Silicon M1/M2/M3/M4 & Intel via nix-darwin)
# 4. Windows 10/11 (via NixOS-WSL2 and Windows Terminal)
# 5. Kubernetes (K3s, MicroK8s, Minikube, or Baremetal clusters via PTES pods)
# ==============================================================================

# Default recipe: Displays a human-readable table of all available operations
default:
    @just --list

# ==============================================================================
# SECTION 1: EPHEMERAL JAILED HERMES DEVELOPER SHELLS (PTES STAGES 0-6)
# ==============================================================================
# These recipes instantiate hermetic, disposable development environments inside
# isolated Linux namespaces (Bubblewrap on Linux/WSL) or POSIX wrappers (macOS).
# Host libraries and system binaries are never modified or contaminated.

# Launch an arbitrary sandboxed developer shell by stage name (default: "default")
# Usage: just dev <stage> (options: default, recon, enum, vuln, exploit, post-exploit, forensics, blue-team, purple-team, osint)
dev stage="default":
    nix develop .#{{stage}}

# PTES Stage 1: Passive Reconnaissance & Open Source Intelligence (OSINT)
# Packages: dnsutils (dig/nslookup), whois, curlie, jq, rage, curl
recon:
    nix develop .#recon

# PTES Stage 2: Active Network Scanning, Port Probing & Service Enumeration
# Packages: nmap, socat, netcat-gnu, tcpdump, curlie, jq
enum:
    nix develop .#enum

# PTES Stage 3: Vulnerability Assessment, CVE Triage & OpenVAS/GVM Integration
# Packages: python3, python-gvm, gvm-tools, curl, jq
vuln:
    nix develop .#vuln

# PTES Stage 4: Controlled Exploitation, PoC Prototyping & Payload Staging
# Packages: python3, pwntools, socat, openssl, curlie
exploit:
    nix develop .#exploit

# PTES Stage 5: Post-Exploitation, Privilege Escalation & Lateral Mapping
# Packages: python3, rage, ssss, openssl, socat, jq
post-exploit:
    nix develop .#post-exploit

# PTES Stage 6: Digital Forensics & ISO/IEC 27037 Dual-Custody Evidence Vault
# Packages: rage (Age), ssss (Shamir Secret Sharing), openssl (AES-GCM), tpm2-tools
forensics:
    nix develop .#forensics

# Defensive Blue Team: Host Auditing, Network Telemetry & Log Analysis
# Packages: btop, ripgrep, jq, tcpdump, curlie
blue-team:
    nix develop .#blue-team

# Purple Team: Adversary Emulation & Collaborative Detection Engineering
# Packages: nmap, python3, socat, btop, ripgrep, jq
purple-team:
    nix develop .#purple-team

# Cyber OSINT: Deep Public Web Footprinting & Entity Correlation
# Packages: dnsutils, whois, curl, curlie, jq, ripgrep
osint:
    nix develop .#osint
```

As you can see, things are much more simplified. The developers of `just` have done a brilliant job providing an intuitive way to invoke commands. Starting reconnaissance operations in the terminal is as simple as running:

```bash
just recon
```

In terms of HermesAgents, the files that govern their personas, operational instructions (`SKILL.md`), and shared memories (`USER.md`, `FLEET_TOPOLOGY.md`, `LESSONS_LEARNED.md`) are mapped to `/etc/hermes/personas`, `/etc/hermes/skills/`, and `/var/lib/hermes-agent/` for Linux and NixOS-based systems (including NixOS-WSL). In contrast, macOS instances of HermesAgent (including the installable HermesDesktop macOS application) place everything related to HermesAgent in the user’s `/Users/username/.hermes` folder.

Note that these paths describe my main fleet configuration. In the colleague flake (`Flake/`), each jailed DevShell instead keeps its persona, skills, and configuration in `~/.cache/jailed-hermes/<stage>/` (mounted inside the sandbox as `~/.hermes`), while shared memories live in `~/.local/share/hermes/memories` (mounted as `~/.hermes/shared-memories`).

By entering a DevShell, the penetration tester is given a reproducible, self-contained environment in which the client’s private data can be wiped during garbage collection workloads—or even further by utilizing a Nix/NixOS flake input called `impermanence`, where the user can decide declaratively which folders get wiped on reboot and which folders are kept intact. This is an ideal approach for conducting extensive workloads involving client private data while protecting confidentiality.

### October 2026 — Memory Synchronization & Telegram Gateway

Since HermesAgents need a method of communication with their user, the creators of HermesAgent provide integrations for popular chat apps such as Telegram, Discord, and others. The choice was made to create a Telegram bot.

Furthermore, Syncthing was selected to synchronize the Markdown files responsible for memory, which are stored in `~/.hermes/memories/`, `MEMORY.md`, `USER.md`, and `USER_FOCUS.md`.

The next stop on the productivity road led to establishing the underlying Telegram Bot Gateway. Initially, I created a token tying one HermesAgent instance to the bot. When I tied multiple HermesAgents to the same Telegram bot via that token, I noticed a major conflict between them because they were all polling the same bot, when the general design expects one HermesAgent per Telegram bot. Since I wanted orchestration across multiple HermesAgents, I learned that you can designate one HermesAgent instance as the primary connection point for the Telegram bot and achieve orchestration via the Agent-2-Agent synchronization feature, sharing skills, credentials, personas, and more. Additionally, the `multiplex_profiles: true` option allows routing messages to different personas or HermesAgent instances from the singular Telegram bot.

### November 2026 — HermesDesktop, Agent-2-Agent & Dual-Custody Evidence Vault

With DevShells, memory synchronization, and the Telegram gateway set up, the next step was simplifying declarative configuration of HermesDesktop instances across Linux and macOS, the command-line interface, and background messaging. This was done by designating the HermesAgent CLI and desktop app configurations to Home Manager, while letting the background HermesAgent daemon run as a NixOS service.

Afterwards, the HermesAgent home folder and backend session token file were standardized so the graphical user interface, command-line interface, and daemon share a unified backend and state. Next, a Hermes profiles sync script was set up via Python by Antigravity to make all personas available to HermesDesktop.

The Agent-2-Agent feature provided the ability for HermesAgents to communicate with each other. Peer endpoints for Ollama were declared in `hermes-config.yaml` along with a Python-based Agent-2-Agent endpoint router. The Ollama endpoints were arranged on my personal infrastructure from most capable to least powerful, based primarily on GPU VRAM and GPU type. Furthermore, these endpoints were configured as fallback providers: HermesAgents attempt to prompt the most capable Ollama endpoint first, and if unavailable, fall back to the next most powerful endpoint, and so on. Tailscale-based Ollama endpoints were added as fallbacks as well—if a system is not connected to the Tailscale network, the LAN address is tried next. To enable orchestration of the entire fleet via Telegram, persona/profile multiplexing was enabled so one primary HermesAgent can direct others from the Telegram chat (for example, typing `/Workstation How do you change a lightbulb?`).

To share this with you, dearest reader, I worked with Antigravity to develop a methodology ensuring secure separation between client data and the penetration tester. It involves generating a pseudo-random 256-bit AES master key in RAM and splitting the key in two via Shamir’s Secret Sharing. Next, the first share is encrypted with the device operator’s public key and the second share with the client’s public key using `rage`. The captured penetration testing file is then encrypted with AES-256-GCM, and everything is bundled into a `.vault` archive in `/var/lib/syncthing/evidence`. Neither the client alone nor the penetration tester can open the captured files separately. This protects client privacy, ensures only authorized individuals can view the contents, and provides verifiable proof of completion or captured flags. The final step unloads the master key from device memory. To decrypt the file, both private keys must be combined.

---

## Lessons Learned

Testing HermesAgent across multiple hosts and local models surfaced several practical engineering lessons that shaped the current setup:

1. **VRAM & context sizing matter on local GPUs:**
   Oversized context windows (such as 64k+ context) or heavy models on limited VRAM (like 8GB-class GPUs or smaller mobile/laptop GPUs) can cause slow generation, timeouts, or memory pressure—making model choice, quantized KV/context limits, and lean prompt/skill loading essential. An oversized `SOUL.md` file caused prompting to crash due to truncation and context compaction. When using larger models such as `qwen3.5:9b`, careful consideration was needed to leave enough context for skill files, MCPs, and ingested information. `qwen2.5-coder:7b` was selected as an alternative and proved highly successful; even though the 9B model worked, it was quite slow.

2. **Config files, paths, and permissions must stay aligned:**
   Nix-based HermesAgent configurations, compared to including `hermes-config.yaml` directly, can produce conflicting results depending on the system. HermesAgents on NixOS and Linux distributions via Nix can conflict in practice with macOS systems due to differing OS folder structures. For persona/profile handling, file permission mismatches can also cause inconsistent behavior.

3. **Telegram & multi-node routing:**
   Running multiple Telegram pollers on the same token causes `409 Conflict` errors, and profile/secret wiring must match the intended gateway/bot setup. Since `agenix` was used in my personal setup, it only needed the correct public SSH keys for the systems in use to decrypt secrets on Nix/NixOS rebuilds.

4. **Ollama endpoints:**
   When Ollama is run on NixOS instances, it runs as a `systemd` service and starts automatically on boot. Since my configuration is Kubernetes-based, the main Ollama endpoint runs in a K3s pod with NVIDIA RTX 3060 Ti passthrough. For other systems used as fallback Ollama endpoints, Ollama was installed directly on the OS (macOS and Windows). On NixOS-WSL, CUDA and ROCm compute are possible with the right NixOS options, along with running a K3s cluster inside NixOS-WSL.

5. **Graphical User Interface vs. Command-Line Interface:**
   The HermesAgent CLI provides a TUI-based interface that is very efficient. HermesDesktop is also highly customizable, offering Plugin, Model Context Protocol, and Skill Marketplaces. While the GUI is very usable, I found the TUI more beneficial due to its snappiness.

6. **Observability:**
   When using HermesAgents via HermesDesktop or the CLI, you can see commands being issued and run, but not always the deeper telemetry you need. Discovering **Arize Phoenix** (web-based tracing and Prometheus/Grafana-style metrics for GPU performance, prompt artifacts, etc.) and **`hermes-hud`** (terminal-based monitoring) provided much better observability.

---

## Personas

The following penetration testing personas were added:

- **`cyber.md`:** General cybersecurity and penetration testing persona.
- **`cyber-recon.md` (`skill-cyber-recon.md`):** Passive reconnaissance and OSINT.
- **`cyber-enum.md` (`skill-cyber-enum.md`):** Active network scanning, port probing, and service enumeration.
- **`cyber-vuln.md` (`skill-cyber-vuln.md`):** Vulnerability assessment and CVE triage.
- **`cyber-exploit.md` (`skill-cyber-exploit.md`):** Controlled exploitation and PoC prototyping.
- **`cyber-post-exploit.md` (`skill-cyber-post-exploit.md`):** Post-exploitation, privilege escalation, and lateral movement.
- **`cyber-cracking.md` (`skill-cyber-cracking.md`):** Credential access and password auditing.
- **`cyber-forensics.md` (`skill-cyber-forensics.md`):** Digital forensics and chain-of-custody evidence handling.