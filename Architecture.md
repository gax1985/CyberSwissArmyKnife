# System Architecture & Nix Flake Primer

This page explains how the **HermesAgents** platform is deployed across a multi-node fleet, and how our **Nix Flake** builds and configures every machine declaratively—written for teammates with no prior Nix or NixOS experience.

---

## 1. Plain-Language Guide: How the Nix Flake Works

Traditional Linux or macOS setups rely on running imperative commands (`apt install`, `brew install`, `pip install`, manual config edits) on each machine one by one. Over time, machines drift out of sync.

Our repository uses **Nix Flakes** to treat operating systems, packages, background services, and AI agent configurations like compiled software:

- **`flake.nix` (The Blueprint & Entry Point):**
  - **`inputs`**: Declares exact pinned versions of external dependencies (`nixpkgs`, `home-manager`, `nix-darwin`, `agenix`, `hermes-agent`, etc.). `flake.lock` records exact Git revisions and cryptographic hashes so every machine builds the exact same versions.
  - **`outputs`**: Combines shared modules (`self.commonModules`), custom package overlays, and host-specific definitions to produce complete system configurations for each target (`nixosConfigurations.<workstation>`, `nixosConfigurations.<server>`, `darwinConfigurations.<macos-client>`).
- **Composable Modules (`Modules/`):**
  - Instead of duplicating configuration across machines, features are broken into small `.nix` files (for example, `HermesDesktop.nix`, `AI-Ollama-CUDA.nix`, `JailedAgentDocuments.nix`).
  - Each host imports only the modules it needs.
- **Sealed Builds & The Nix Store (`/nix/store`):**
  - Every package and dependency is built into an immutable, read-only directory under `/nix/store/<hash>-<name>`.
  - Because HermesAgent runs inside a sealed Nix environment (`uv2nix`), standard `pip install` or Homebrew binaries in `/opt/homebrew` are invisible to it—dependencies must be declared inside the Nix module (`extraDependencyGroups` and `extraPackages`) so Nix wires them directly into the agent's runtime path.
- **Home Manager (`home-manager`):**
  - Manages user-level dotfiles, launchers, and user services (`~/.hermes/`, `~/.agents/`, `.desktop` entries) consistently across both NixOS (Linux) and `nix-darwin` (macOS).
  - For files that Hermes updates at runtime (such as logs, SQLite state databases, and newly created `SKILL.md` files), `mkOutOfStoreSymlink` creates a standard writable symlink pointing directly into the working repository rather than the read-only `/nix/store`.
- **Agenix (`secrets/` & `Modules/Infrastructure/Agenix.nix`):**
  - Because `/nix/store` is world-readable, plaintext API keys and passwords are never placed in `.nix` files.
  - Secrets are encrypted in Git as `.age` files and decrypted only at boot/activation into RAM-backed `/run/agenix/<secret-name>` paths, then loaded by services via `EnvironmentFile`.
- **Applying Changes (`nixos-rebuild` / `darwin-rebuild` / `just`):**
  - Running `sudo nixos-rebuild switch --flake .#<host>` (or `darwin-rebuild switch` on macOS, or `just` helper recipes) evaluates the Nix code, builds any changed derivations, updates symlinks, and restarts affected systemd/launchd services atomically—with instant rollback if anything breaks.

---

## 2. Multi-Node Fleet Topology & Hardware Calibration

Rather than running heavy AI models on thin clients, workloads are split across specialized nodes connected over LAN and a private WireGuard/Tailscale mesh:

| Node Role                                   | Hardware Class & OS                     | Role in Fleet                                                                                                        | Default Model & Routing Strategy                                         |
| :------------------------------------------ | :-------------------------------------- | :------------------------------------------------------------------------------------------------------------------- | :----------------------------------------------------------------------- |
| **Primary GPU Node** (`<GPU_NODE_IP>`)      | 8GB VRAM Dedicated GPU, NixOS Container | Primary GPU inference server (`Ollama :11434`), CI controller, and single-poller Telegram gateway (`<telegram-bot>`) | `qwen2.5-coder:7b` (`32k` ctx, `q8_0` KV cache, `OLLAMA_NUM_PARALLEL=1`) |
| **Orchestrator Node** (`<ORCHESTRATOR_IP>`) | Headless Linux Container                | Autonomous orchestrator, Hermes Web Dashboard (`:9119`), Kanban API, and Syncthing mesh anchor                       | Routes heavy inference to `<GPU_NODE_IP>`                                |
| **Kubernetes Cluster (K3s)**                | Lightweight Kubernetes                  | Hosts containerized PTES pods, CI runners, and observability stack                                                   | Connects to `<GPU_NODE_IP>` Ollama via cluster env vars                  |
| **Linux Workstation**                       | 2GB VRAM Mobile GPU, NixOS              | Daily workstation, A2A endpoint (`:9900`), and fleet telemetry HUD                                                   | Local SLMs (`qwen2.5-coder:1.5b`, `granite3.1:2b`); offloads             |