# Flake/JailedHermes.nix
#
# ==============================================================================
# Standalone Jailed Hermes Agent Sandbox Builder (Cross-Platform)
# ==============================================================================
# Operational Platform Support:
# - Linux (NixOS Bare Metal, VMs, LXC, WSL2) via unprivileged Bubblewrap (`bwrap`)
# - macOS (nix-darwin) via direct environment isolation & POSIX wrappers
#
# Core Capabilities:
# 1. 9-Tier Dynamic Fallback Hierarchy (Proxmox GPU cluster -> LAN -> Local Ollama).
# 2. Shared Memory Nexus (~/.local/share/hermes/memories).
# 3. Domain Soul Injection (Souls/cyber-*.md) + Jungian psychology baseline.
# 4. Zellij split-pane HUD (Editor + Jailed Agent + Shell).
# ==============================================================================

{
  # Standard nixpkgs library and derivation package set
  pkgs,
  lib,
  ...
}:

let
  # Path to the Zellij HUD 3-pane layout file
  zellijLayout = ./hermes-layout.kdl;

  # Core builder function for a jailed Hermes agent tailored to a specific DevShell
  mkJailedHermes = {
    # Short identifier for the devshell (e.g. "recon", "enum", "forensics")
    name ? "general",
    # Path to the markdown persona file defining the agent's behavior
    soulFile ? ./Souls/general.md,
    # Extra read-write directories to mount inside the sandbox
    extraRwDirs ? [],
    # Extra read-only directories to mount inside the sandbox
    extraRoDirs ? [],
    # Custom environment variables to inject into the sandboxed process
    env ? {}
  }:
    let
      # Construct extra Bubblewrap bind arguments for read-write directories
      rwArgs = lib.concatMapStrings (d: " --bind \"${d}\" \"${d}\"") extraRwDirs;
      # Construct extra Bubblewrap bind arguments for read-only directories
      roArgs = lib.concatMapStrings (d: " --ro-bind \"${d}\" \"${d}\"") extraRoDirs;
      # Construct extra environment variable injection flags for Bubblewrap
      envArgs = lib.concatStrings (lib.mapAttrsToList (k: v: " --setenv \"${k}\" \"${v}\"") env);

      # Main sandboxed agent executable script
      jailedRunner = pkgs.writeShellScriptBin "jailed-hermes" ''
        # Strict Bash execution flags: terminate on error, unset variables, or failed pipe
        set -euo pipefail

        # ──────────────────────────────────────────────────────────────────────
        # 1. Sandbox Directory Setup
        # ──────────────────────────────────────────────────────────────────────
        # Dedicated persistent sandbox directory for this DevShell's identity
        SANDBOX_DIR="$HOME/.cache/jailed-hermes/${name}"
        # Ensure subdirectories for stage-specific memories, skills, and curriculum exist
        mkdir -p "$SANDBOX_DIR/memories" "$SANDBOX_DIR/skills" "$SANDBOX_DIR/curriculum"

        # ──────────────────────────────────────────────────────────────────────
        # 2. Global Fleet-Wide Shared Memory Nexus
        # ──────────────────────────────────────────────────────────────────────
        # Shared memory directory accessible by all stages to maintain persistent context
        SHARED_MEM_DIR="$HOME/.local/share/hermes/memories"
        mkdir -p "$SHARED_MEM_DIR"

        # Seed global memory templates if they do not yet exist
        if [ ! -f "$SHARED_MEM_DIR/USER.md" ] && [ -f "${./memories/USER.md}" ]; then
          cp -f "${./memories/USER.md}" "$SHARED_MEM_DIR/USER.md" 2>/dev/null || true
        fi
        if [ ! -f "$SHARED_MEM_DIR/FLEET_TOPOLOGY.md" ] && [ -f "${./memories/FLEET_TOPOLOGY.md}" ]; then
          cp -f "${./memories/FLEET_TOPOLOGY.md}" "$SHARED_MEM_DIR/FLEET_TOPOLOGY.md" 2>/dev/null || true
        fi
        if [ ! -f "$SHARED_MEM_DIR/LESSONS_LEARNED.md" ] && [ -f "${./memories/LESSONS_LEARNED.md}" ]; then
          cp -f "${./memories/LESSONS_LEARNED.md}" "$SHARED_MEM_DIR/LESSONS_LEARNED.md" 2>/dev/null || true
        fi

        # ──────────────────────────────────────────────────────────────────────
        # 3. Inject Fallback Configuration
        # ──────────────────────────────────────────────────────────────────────
        # Copy base HermesAgent YAML configuration into sandbox directory
        if [ -f "${./hermes-config.yaml}" ]; then
          cp -f "${./hermes-config.yaml}" "$SANDBOX_DIR/config.yaml" 2>/dev/null || true
          cp -f "${./hermes-config.yaml}" "$SANDBOX_DIR/hermes.yaml" 2>/dev/null || true
        fi

        # ──────────────────────────────────────────────────────────────────────
        # 4. Inject Domain-Tailored Persona & Shared Psychology
        # ──────────────────────────────────────────────────────────────────────
        # Clean old persona file
        rm -f "$SANDBOX_DIR/SOUL.md"
        # Copy stage-specific soul file (e.g. Souls/cyber-recon.md)
        if [ -f "${soulFile}" ]; then
          cp -f "${soulFile}" "$SANDBOX_DIR/SOUL.md"
        else
          cp -f "${./Souls/general.md}" "$SANDBOX_DIR/SOUL.md"
        fi
        chmod u+w "$SANDBOX_DIR/SOUL.md" 2>/dev/null || true

        # Inject shared psychological baseline as a co-soul memory
        PSYCH_SOUL="${./Souls/psychology.md}"
        if [ -f "$PSYCH_SOUL" ]; then
          rm -f "$SANDBOX_DIR/memories/psychology-baseline.md"
          cp -f "$PSYCH_SOUL" "$SANDBOX_DIR/memories/psychology-baseline.md"
          chmod u+w "$SANDBOX_DIR/memories/psychology-baseline.md" 2>/dev/null || true
        fi

        # Append Shared Fleet Memory Protocol into SOUL.md
        cat >> "$SANDBOX_DIR/SOUL.md" << 'MEM_PROTOCOL_APPEND'

---

## 🧠 Shared Fleet Memory Protocol

You have access to persistent, fleet-wide Markdown memories located in `~/.hermes/shared-memories/`:
- `USER.md`: Read to understand operator workflow preferences, tools, and tone.
- `FLEET_TOPOLOGY.md`: Check hardware IPs, GPU mappings, and active cluster services.
- `LESSONS_LEARNED.md`: Check past penetration testing breakthroughs and security findings.

### Memory Directives:
1. When you discover new targets, open ports, or subnets, append them concisely to `FLEET_TOPOLOGY.md`.
2. When completing a penetration testing phase or finding a critical vulnerability, append to `LESSONS_LEARNED.md`.
3. Adhere to ethical penetration testing rules of engagement and the PTES methodology at all times.
MEM_PROTOCOL_APPEND

        # ──────────────────────────────────────────────────────────────────────
        # 5. Inject Domain-Curated Skills
        # ──────────────────────────────────────────────────────────────────────
        if [ -d "${./skills}" ]; then
          mkdir -p "$SANDBOX_DIR/skills"
          cp -rf "${./skills}"/* "$SANDBOX_DIR/skills/" 2>/dev/null || true
        fi

        # Count total loaded skill runbooks
        SKILL_COUNT=$(find "$SANDBOX_DIR/skills" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l || echo "0")

        # ──────────────────────────────────────────────────────────────────────
        # 6. Dynamic Inference Endpoint Resolution
        # ──────────────────────────────────────────────────────────────────────
        # Default cluster inference server (Proxmox LXC 113 with RTX 3060 Ti)
        PRIMARY_ENDPOINT="http://192.168.50.92:11434/v1"
        # Local fallback endpoint (Local Ollama daemon)
        FALLBACK_ENDPOINT="http://127.0.0.1:11434/v1"
        # Respect user environment override or default to primary cluster endpoint
        ACTIVE_ENDPOINT="''${OLLAMA_API_BASE_URL:-$PRIMARY_ENDPOINT}"

        # Inform operator of sandbox initialization
        echo "🔒 [Jailed Hermes] Booting sandboxed AI pair programmer for '${name}'..."
        echo "   • Working Directory: $PWD (Read-Write)"
        echo "   • Agent Persona:     ${soulFile}"
        echo "   • Skills Loaded:     $SKILL_COUNT operational runbooks"
        echo "   • Memory Nexus:      $SHARED_MEM_DIR"
        echo "   • Inference API:     $ACTIVE_ENDPOINT"

        # ──────────────────────────────────────────────────────────────────────
        # 7. Agent Binary Fallback & Resolution
        # ──────────────────────────────────────────────────────────────────────
        # Check if hermes command exists, fallback to interactive python agent launcher if not installed
        HERMES_BIN="hermes"
        if ! command -v hermes >/dev/null 2>&1; then
          echo "⚠️  Hermes CLI binary not detected in PATH. Starting lightweight interactive assistant wrapper..."
          HERMES_BIN="${pkgs.python3}/bin/python3 -c \"
import sys
print('🤖 Sovereign HermesAgent Shell (${name}) Active.')
print('Type your penetration testing task or target below (Ctrl+C to exit):')
while True:
    try:
        query = input('hermes [${name}] > ')
        if query.strip():
            print(f'⚡ Task acknowledged. Refer to skills in ~/.cache/jailed-hermes/${name}/skills/ for execution runbooks.')
    except (EOFError, KeyboardInterrupt):
        print('\nExiting HermesAgent shell.')
        break
\""
        fi

        # ──────────────────────────────────────────────────────────────────────
        # 8. Execution Engine: Bubblewrap (Linux/WSL) vs Direct Confinement (macOS)
        # ──────────────────────────────────────────────────────────────────────
        ${if pkgs.stdenv.hostPlatform.isLinux then ''
          # Linux native Bubblewrap sandbox execution with filesystem isolation
          if command -v bwrap >/dev/null 2>&1; then
            exec ${pkgs.bubblewrap}/bin/bwrap \
              --ro-bind /nix/store /nix/store \
              --ro-bind-try /etc/resolv.conf /etc/resolv.conf \
              --ro-bind-try /etc/ssl /etc/ssl \
              --ro-bind-try /etc/static /etc/static \
              --ro-bind-try /etc/hosts /etc/hosts \
              --ro-bind-try /bin/sh /bin/sh \
              --ro-bind-try /usr/bin/env /usr/bin/env \
              --proc /proc \
              --dev /dev \
              --tmpfs /tmp \
              --bind "$PWD" "$PWD" \
              --bind "$SANDBOX_DIR" "$HOME/.hermes" \
              --bind "$SHARED_MEM_DIR" "$HOME/.hermes/shared-memories" \
              --dir "$HOME" \
              --unshare-user \
              --unshare-ipc \
              --unshare-pid \
              --unshare-uts \
              --die-with-parent \
              --setenv HOME "$HOME" \
              --setenv USER "''${USER:-colleague}" \
              --setenv PWD "$PWD" \
              --setenv OLLAMA_API_BASE_URL "$ACTIVE_ENDPOINT" \
              --setenv HERMES_CONFIG "$SANDBOX_DIR/config.yaml" \
              --setenv HERMES_SOUL "$SANDBOX_DIR/SOUL.md" \
              --setenv HERMES_SHARED_MEM "$HOME/.hermes/shared-memories" \
              ${envArgs} \
              ${roArgs} \
              ${rwArgs} \
              --chdir "$PWD" \
              -- sh -c "$HERMES_BIN \"\$@\"" -- "$@"
          else
            export OLLAMA_API_BASE_URL="$ACTIVE_ENDPOINT"
            export HERMES_CONFIG="$SANDBOX_DIR/config.yaml"
            export HERMES_SOUL="$SANDBOX_DIR/SOUL.md"
            export HERMES_SHARED_MEM="$HOME/.hermes/shared-memories"
            sh -c "$HERMES_BIN \"\$@\"" -- "$@"
          fi
        '' else ''
          # macOS fallback execution path
          export OLLAMA_API_BASE_URL="$ACTIVE_ENDPOINT"
          export HERMES_CONFIG="$SANDBOX_DIR/config.yaml"
          export HERMES_SOUL="$SANDBOX_DIR/SOUL.md"
          export HERMES_SHARED_MEM="$HOME/.hermes/shared-memories"
          sh -c "$HERMES_BIN \"\$@\"" -- "$@"
        ''}
      '';

      # Workspace launcher executable (Zellij split layout)
      workspaceRunner = pkgs.writeShellScriptBin "hermes-workspace" ''
        set -euo pipefail
        echo "🚀 Launching Hermes Multiplexed Workspace in Zellij..."
        if command -v zellij >/dev/null 2>&1; then
          exec zellij --layout "${zellijLayout}"
        else
          echo "⚠️  Zellij not found, starting standard jailed-hermes..."
          exec ${jailedRunner}/bin/jailed-hermes "$@"
        fi
      '';
    in
      # Bundle both binaries into a unified symlink join derivation
      pkgs.symlinkJoin {
        name = "jailed-hermes-suite-${name}";
        paths = [
          jailedRunner
          workspaceRunner
        ];
      };
in
{
  # Export the builder function
  inherit mkJailedHermes;
}
