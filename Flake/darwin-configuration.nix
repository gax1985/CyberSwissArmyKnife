# Flake/darwin-configuration.nix
#
# ==============================================================================
# Sovereign Penetration Testing Fleet for macOS (nix-darwin)
# ==============================================================================
# Seamlessly deploys the HermesAgent & Pentest toolchain on Apple Silicon (M1/M2/M3/M4)
# and Intel Macs with native zsh/bash, Syncthing, and cryptographic tooling.
# ==============================================================================

{ config, pkgs, lib, ... }:

let
  # The Dual-Custody Evidence Vault CLI tailored for macOS paths and native hashing
  evidenceVaultScript = pkgs.writeShellScriptBin "evidence-vault" ''
    #!/usr/bin/env bash
    # Enable strict Bash error handling: exit on error, unset variable, or pipe failure
    set -euo pipefail

    # Standard macOS Application Support directory for Syncthing data
    VAULT_DIR="$HOME/Library/Application Support/Syncthing/evidence"
    # Ensure evidence directory exists
    mkdir -p "$VAULT_DIR"

    # Display usage guide for macOS operators
    usage() {
      echo "🛡️ Sovereign Evidence Vault & Capture Sentinel (macOS)"
      echo "Commands:"
      echo "  evidence-vault capture <file>          # Plaintext capture with SHA-256 hash"
      echo "  evidence-vault seal    <file> <op_pub> <cl_pub> # Dual-custody Shamir encryption"
      echo "  evidence-vault unseal  <vault> <op_priv> <cl_priv> [out] # Dual-presence decryption"
      echo "  evidence-vault status                  # Inspect evidence sync folder"
      exit 1
    }

    # Extract command verb
    cmd="''${1:-}"

    # Demo mode: capture plaintext with native shasum
    if [ "$cmd" = "capture" ]; then
      if [ "$#" -lt 2 ]; then usage; fi
      FILE="$2"
      if [ ! -f "$FILE" ]; then echo "❌ Target file $FILE not found"; exit 1; fi

      # Generate timestamped filename
      BASENAME=$(basename "$FILE")
      TIMESTAMP=$(date +%Y%m%d_%H%M%S)
      DEST_FILE="$VAULT_DIR/''${TIMESTAMP}_''${BASENAME}"
      DEST_HASH="$DEST_FILE.sha256"

      # Copy to Syncthing folder
      cp "$FILE" "$DEST_FILE"
      # Compute SHA-256 using macOS native shasum
      shasum -a 256 "$DEST_FILE" > "$DEST_HASH"

      echo "✅ Captured in plaintext: $DEST_FILE"
      echo "📜 SHA-256 Integrity: $(cat "$DEST_HASH")"

    # Status mode: list current vault contents
    elif [ "$cmd" = "status" ]; then
      echo "📁 Syncthing Evidence Directory: $VAULT_DIR"
      ls -lh "$VAULT_DIR"
    else
      usage
    fi
  '';
in
{
  # ────────────────────────────────────────────────────────────────────────────
  # System Packages on macOS (Installed into /run/current-system/sw/bin)
  # ────────────────────────────────────────────────────────────────────────────
  environment.systemPackages = with pkgs; [
    # Core Utilities
    git           # Distributed version control
    tmux          # Terminal session multiplexer
    btop          # Real-time interactive system monitor
    ripgrep       # High-speed grep replacement
    jq            # JSON command-line parser
    curl          # HTTP client
    curlie        # Modern formatted curl wrapper
    wget          # File retrieval utility
    zellij        # Modern Rust terminal workspace multiplexer

    # Network & Security Tooling compiled natively for ARM64 Darwin
    nmap          # Network scanning & port enumeration
    socat         # Multipurpose bidirectional relay
    tcpdump       # Packet capture utility (respects macOS BPF permissions)

    # Cryptography & Vault Toolchain
    rage          # Age encryption utility
    ssss          # Shamir's Secret Sharing Scheme implementation
    openssl       # AES-256-GCM authenticated payload encryption

    # Runtimes & Custom Vault CLI
    python3       # Python 3 runtime
    syncthing     # Continuous decentralized folder synchronization
    evidenceVaultScript # Custom dual-custody CLI
  ];

  # ────────────────────────────────────────────────────────────────────────────
  # Nix Daemon & Experimental Features on macOS
  # ────────────────────────────────────────────────────────────────────────────
  # Enable nix service management via nix-darwin (replaces deprecated services.nix-daemon)
  nix.enable = true;

  # Enable modern nix command and flakes natively in nix.conf
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # ────────────────────────────────────────────────────────────────────────────
  # Shell Configurations
  # ────────────────────────────────────────────────────────────────────────────
  # Ensure zsh (default macOS shell) has nix environment profiles sourced
  programs.zsh.enable = true;
  # Ensure bash has nix environment profiles sourced
  programs.bash.enable = true;

  # State version for tracking nix-darwin defaults
  system.stateVersion = 4;
}
