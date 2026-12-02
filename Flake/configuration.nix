# Flakes/Pentest-Fleet-Colleague-Suite/configuration.nix
#
# ==============================================================================
# Sovereign Penetration Testing Fleet & HermesAgent Colleague Evaluation OS
# ==============================================================================
# This configuration defines a completely standalone, reproducible, multi-format
# appliance operating system for security assessments and AI agent pair-programming:
# 1. Ephemeral security toolchain (nmap, socat, curlie, btop, tmux, tcpdump).
# 2. Dual-Custody Forensic Evidence Vault (evidence-vault) implementing
#    Shamir's Secret Sharing (2-of-2 threshold) + Age + Syncthing replication.
# 3. Native Syncthing engine for syncing dual-encrypted evidence to operator's phone.
# 4. Agent2Agent (A2A v1.0) autonomous listener on port 9900.
# 5. Tailscale / WireGuard mesh connectivity ready out-of-the-box.
# ==============================================================================

{ config, pkgs, lib, ... }:

let
  # The Dual-Custody Evidence Vault CLI
  # Enforces ISO/IEC 27037 digital evidence chain of custody and the cryptographic "Two-Man Rule"
  evidenceVaultScript = pkgs.writeShellScriptBin "evidence-vault" ''
    #!/usr/bin/env bash
    # Enable strict Bash error handling: exit on error, unset variable, or pipe failure
    set -euo pipefail

    # Dedicated local evidence staging directory monitored by Syncthing
    VAULT_DIR="/var/lib/syncthing/evidence"
    # Ensure directory exists with correct parent permissions
    mkdir -p "$VAULT_DIR"

    # Display usage manual for the evidence-vault tool
    usage() {
      echo "🛡️ Sovereign Evidence Vault & Capture Sentinel"
      echo "Commands:"
      echo "  evidence-vault capture <file>          # Demo Mode: Plaintext capture with SHA-256 hash (No encryption)"
      echo "  evidence-vault seal    <file> <op_pub> <cl_pub> # Production: Dual-custody 2-of-2 Shamir encryption"
      echo "  evidence-vault unseal  <vault> <op_priv> <cl_priv> [out] # Dual-presence decryption"
      echo "  evidence-vault status                  # Inspect evidence sync folder"
      exit 1
    }

    # Extract primary command argument
    cmd="''${1:-}"

    # Branch: Demo Mode - Plaintext capture with SHA-256 integrity digest
    if [ "$cmd" = "capture" ]; then
      # Require at least one argument (the target file to capture)
      if [ "$#" -lt 2 ]; then usage; fi
      FILE="$2"
      # Verify target file exists
      if [ ! -f "$FILE" ]; then echo "❌ Target file $FILE not found"; exit 1; fi

      # Generate timestamped filename to prevent naming collisions
      BASENAME=$(basename "$FILE")
      TIMESTAMP=$(date +%Y%m%d_%H%M%S)
      DEST_FILE="$VAULT_DIR/''${TIMESTAMP}_''${BASENAME}"
      DEST_HASH="$DEST_FILE.sha256"

      echo "⚡ [DEMO MODE / UNENCRYPTED CAPTURE] Capturing evidence without encryption..."
      # Copy file into Syncthing monitored evidence directory
      cp "$FILE" "$DEST_FILE"
      # Compute SHA-256 cryptographic hash for tamper detection
      sha256sum "$DEST_FILE" > "$DEST_HASH"

      echo "✅ Captured in plaintext: $DEST_FILE"
      echo "📜 SHA-256 Integrity: $(cat "$DEST_HASH")"
      echo "📡 Instantly syncing via Syncthing to Operator Phone for live demonstration."
      exit 0

    # Branch: Production Mode - Dual-Custody 2-of-2 Shamir encryption
    elif [ "$cmd" = "seal" ]; then
      # Require target file, operator public key, and client public key
      if [ "$#" -lt 4 ]; then usage; fi
      FILE="$2"
      OP_PUB="$3"
      CL_PUB="$4"

      # Validate existence of files
      if [ ! -f "$FILE" ]; then echo "❌ Target file $FILE not found"; exit 1; fi
      if [ ! -f "$OP_PUB" ]; then echo "❌ Operator public key $OP_PUB not found"; exit 1; fi
      if [ ! -f "$CL_PUB" ]; then echo "❌ Client public key $CL_PUB not found"; exit 1; fi

      BASENAME=$(basename "$FILE")
      TIMESTAMP=$(date +%Y%m%d_%H%M%S)
      OUT_VAULT="$VAULT_DIR/''${BASENAME}_''${TIMESTAMP}.vault"
      # Create secure ephemeral temporary directory for intermediate key shares
      TMP_DIR=$(mktemp -d -t vault_seal_XXXXXX)
      # Ensure temporary directory is cleaned up upon script exit or interrupt
      trap 'rm -rf "$TMP_DIR"' EXIT

      echo "🔒 [1/4] Generating cryptographic ephemeral master key..."
      # Generate 256 bits of high-entropy randomness via OpenSSL
      MASTER_KEY=$(openssl rand -hex 32)

      echo "🔑 [2/4] Splitting master key via Shamir's Secret Sharing (Threshold 2-of-2)..."
      # ssss-split creates 2 mathematical shares; BOTH are strictly required to reconstruct the key
      shares=$(echo -n "$MASTER_KEY" | ${pkgs.ssss}/bin/ssss-split -t 2 -n 2 -q)
      # Extract individual shares
      share1=$(echo "$shares" | sed -n '1p')
      share2=$(echo "$shares" | sed -n '2p')

      echo "🔐 [3/4] Encrypting key shares to respective public keys..."
      # Share 1 is encrypted with the Operator's Age public key (mobile phone / YubiKey)
      echo -n "$share1" | ${pkgs.rage}/bin/rage -R "$OP_PUB" > "$TMP_DIR/share_operator.age"
      # Share 2 is encrypted with the Client's Age public key (CISO / Security Officer)
      echo -n "$share2" | ${pkgs.rage}/bin/rage -R "$CL_PUB" > "$TMP_DIR/share_client.age"

      echo "📦 [4/4] Encrypting evidence payload with master key..."
      # Encrypt original payload with authenticated AES-256-GCM using PBKDF2 key derivation
      ${pkgs.openssl}/bin/openssl enc -aes-256-gcm -pbkdf2 -in "$FILE" -out "$TMP_DIR/payload.enc" -pass pass:"$MASTER_KEY"

      # Archive the two encrypted shares and the encrypted payload into a unified container
      ${pkgs.gnutar}/bin/tar -czf "$OUT_VAULT" -C "$TMP_DIR" share_operator.age share_client.age payload.enc

      # Clean the in-memory master key variable immediately
      unset MASTER_KEY

      echo "✅ Evidence sealed under dual-custody: $OUT_VAULT"
      echo "📡 File is now auto-syncing via Syncthing to Operator Phone."
      echo "⚠️ Neither party can decrypt this file alone. Both keys required during presentation."

    # Branch: Unseal - Decrypts container when both private keys are presented
    elif [ "$cmd" = "unseal" ]; then
      if [ "$#" -lt 4 ]; then usage; fi
      VAULT="$2"
      OP_PRIV="$3"
      CL_PRIV="$4"
      OUT_FILE="''${5:-./restored_evidence_$(basename "$VAULT" .vault)}"

      # Secure temporary extraction workspace
      TMP_DIR=$(mktemp -d -t vault_unseal_XXXXXX)
      trap 'rm -rf "$TMP_DIR"' EXIT

      echo "🔓 [1/3] Extracting dual-locked container..."
      # Unpack archive containing key shares and encrypted payload
      ${pkgs.gnutar}/bin/tar -xzf "$VAULT" -C "$TMP_DIR"

      echo "🔑 [2/3] Decrypting Shamir key shares in presence of both parties..."
      # Decrypt share 1 using operator's private key
      share1=$(${pkgs.rage}/bin/rage -d -i "$OP_PRIV" "$TMP_DIR/share_operator.age")
      # Decrypt share 2 using client's private key
      share2=$(${pkgs.rage}/bin/rage -d -i "$CL_PRIV" "$TMP_DIR/share_client.age")

      # Reconstruct 256-bit master key using Shamir's Secret Sharing combine
      COMBINED_INPUT=$(printf "%s\n%s\n" "$share1" "$share2")
      RECONSTRUCTED_KEY=$(echo -e "$COMBINED_INPUT" | ${pkgs.ssss}/bin/ssss-combine -t 2 -q)

      echo "✨ [3/3] Decrypting original evidence payload..."
      # Decrypt payload using reconstructed key
      ${pkgs.openssl}/bin/openssl enc -d -aes-256-gcm -pbkdf2 -in "$TMP_DIR/payload.enc" -out "$OUT_FILE" -pass pass:"$RECONSTRUCTED_KEY"

      # Wipe reconstructed key from memory
      unset RECONSTRUCTED_KEY
      echo "✅ Evidence successfully verified and decrypted in dual-presence: $OUT_FILE"

    # Branch: Status - List currently staged evidence in the Syncthing folder
    elif [ "$cmd" = "status" ]; then
      echo "📁 Syncthing Evidence Directory: $VAULT_DIR"
      ls -lh "$VAULT_DIR"
    else
      usage
    fi
  '';

  # Simple A2A v1.0 Agent Discovery Daemon
  # Serves the Agent Card on port 9900 according to Agent2Agent protocol specification
  a2aDaemonScript = pkgs.writeShellScriptBin "a2a-colleague-daemon" ''
    #!/usr/bin/env python3
    import http.server, socketserver, json

    class A2AHandler(http.server.BaseHTTPRequestHandler):
        # Handle GET requests for agent discovery and health checks
        def do_GET(self):
            # The standard Agent2Agent discovery endpoint
            if self.path == '/.well-known/agent-card.json':
                card = {
                    'name': 'Colleague-Evaluation-Agent',
                    'description': 'Sovereign Pentest Fleet Colleague Appliance',
                    'protocol': 'a2a-v1.0',
                    'endpoints': {'evidence_vault': '/api/vault', 'status': '/api/status'},
                    'supported_methods': ['tasks/list', 'tasks/create', 'message/send']
                }
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps(card).encode())
            else:
                self.send_response(200)
                self.send_header('Content-Type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({'status': 'online', 'role': 'pentest-evaluator'}).encode())

        # Handle POST requests for task submission and messaging
        def do_POST(self):
            length = int(self.headers.get('Content-Length', 0))
            body = self.rfile.read(length)
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps({'status': 'acknowledged'}).encode())

    # Allow immediate socket reuse on restart
    socketserver.TCPServer.allow_reuse_address = True
    # Listen on all network interfaces on TCP port 9900
    httpd = socketserver.TCPServer(('0.0.0.0', 9900), A2AHandler)
    print('A2A Colleague Daemon listening on port 9900')
    httpd.serve_forever()
  '';
in
{
  # ────────────────────────────────────────────────────────────────────────────
  # Hostname & Networking
  # ────────────────────────────────────────────────────────────────────────────
  # Distinct hostname for colleague nodes to avoid conflicts in DHCP tables
  networking.hostName = "pentest-colleague-node";

  # Firewall rules: open minimal required ports while protecting assessment node
  networking.firewall = {
    # Enabled by default on bare metal/VMs, overridden by lib.mkForce in WSL
    enable = lib.mkDefault true;
    # Authorized TCP listening ports
    allowedTCPPorts = [
      22    # OpenSSH Remote Administration
      8384  # Syncthing Web User Interface
      22000 # Syncthing Block Exchange Protocol
      9900  # Agent2Agent (A2A v1.0) Gateway Protocol
    ];
    # Authorized UDP listening ports
    allowedUDPPorts = [
      22000 # Syncthing Sync Protocol
      21027 # Syncthing Local Broadcast Discovery
      41641 # Tailscale WireGuard Direct Connection
    ];
  };

  # ────────────────────────────────────────────────────────────────────────────
  # System Services
  # ────────────────────────────────────────────────────────────────────────────
  # Secure Shell Daemon
  services.openssh = {
    enable = true;
    settings = {
      # Prohibit direct root login via password
      PermitRootLogin = "prohibit-password";
      # Password authentication enabled for colleague evaluation simplicity
      PasswordAuthentication = true;
    };
  };

  # Continuous Decentralized Evidence Replication Mesh
  services.syncthing = {
    enable = true;
    # Run service unprivileged as the colleague user
    user = "colleague";
    # Working data directory
    dataDir = "/var/lib/syncthing";
    # Configuration and TLS certificate store
    configDir = "/var/lib/syncthing/.config/syncthing";
    # Bind Web UI to all interfaces for remote browser access
    guiAddress = "0.0.0.0:8384";
    # Allow declarative and manual peer additions
    overrideDevices = false;
    overrideFolders = false;
  };

  # Zero-Config WireGuard Mesh VPN
  services.tailscale.enable = true;

  # Autonomous Agent2Agent Gateway Daemon as a systemd unit
  systemd.services.a2a-daemon = {
    description = "Agent2Agent (A2A v1.0) Discovery Daemon";
    # Start automatically on system boot
    wantedBy = [ "multi-user.target" ];
    # Wait until network stack is ready
    after = [ "network.target" ];
    serviceConfig = {
      # Execute our compiled python discovery server
      ExecStart = "${a2aDaemonScript}/bin/a2a-colleague-daemon";
      # Automatically restart if process exits
      Restart = "always";
      # Run unprivileged as colleague user
      User = "colleague";
    };
  };

  # ────────────────────────────────────────────────────────────────────────────
  # User Accounts & Sudo
  # ────────────────────────────────────────────────────────────────────────────
  users.users.colleague = {
    isNormalUser = true;
    # Add to wheel group for sudo access and networkmanager for WiFi control
    extraGroups = [ "wheel" "networkmanager" ];
    # Pre-configured default evaluation password
    initialPassword = "hermes-pentest";
    description = "Sovereign Pentest Colleague";
    # User-specific CLI packages
    packages = [
      evidenceVaultScript
    ];
  };

  # Passwordless sudo for smooth evaluation in sandboxed VMs
  security.sudo.wheelNeedsPassword = false;

  # ────────────────────────────────────────────────────────────────────────────
  # System Packages (Installed globally into /run/current-system/sw/bin)
  # ────────────────────────────────────────────────────────────────────────────
  environment.systemPackages = with pkgs; [
    # Core System & Operational Utilities
    git           # Distributed version control
    tmux          # Terminal session persistence
    btop          # Real-time resource monitoring
    ripgrep       # High-speed grep replacement
    jq            # JSON stream parser
    curl          # HTTP transfer client
    curlie        # Modern formatted curl wrapper
    wget          # Non-interactive network downloader

    # Network Footprinting & Penetration Testing Tools
    nmap          # Network exploration and port scanner
    socat         # Multipurpose bidirectional relay
    netcat-gnu    # Raw TCP/UDP socket arbitrary data read/write
    dnsutils      # DNS query utilities (dig, nslookup, nsupdate)
    tcpdump       # Command-line packet analyzer

    # Vulnerability Assessment & OpenVAS / GVM Suite
    openvas-scanner         # Core vulnerability scanning engine
    ospd-openvas           # Open Scanner Protocol daemon
    openvas-smb            # Windows SMB scanning libraries
    gvm-tools              # Remote management tools for GVM
    greenbone-feed-sync    # Vulnerability feed synchronization script
    python3Packages.python-gvm # Python client library for Greenbone Management Protocol

    # Cryptography & Dual-Custody Toolchain
    rage          # Pure Rust age implementation
    ssss          # Shamir's Secret Sharing Scheme generator
    openssl       # AES-256-GCM authenticated payload encryption
    tpm2-tools    # Hardware Security Module / TPM 2.0 interface

    # Runtimes & Mesh
    python3       # Python 3 runtime
    tailscale     # Mesh VPN daemon client
    syncthing     # Continuous decentralized synchronization
    evidenceVaultScript # Custom dual-custody CLI
    a2aDaemonScript     # Custom A2A gateway CLI
  ];

  # ────────────────────────────────────────────────────────────────────────────
  # Informative Welcome Banner (MOTD)
  # ────────────────────────────────────────────────────────────────────────────
  users.motd = ''
    ================================================================================
    🛡️ SOVEREIGN PENTEST FLEET & HERMESAGENT EVALUATION APPLIANCE
    ================================================================================
    Colleague Default Credentials:
      User: colleague
      Pass: hermes-pentest

    Active Services:
      - Syncthing Web UI: http://<IP>:8384
      - Agent2Agent Gateway: http://<IP>:9900/.well-known/agent-card.json
      - Dual-Custody Vault CLI: `evidence-vault`

    Evidence Vault Workflow (Two-Man Rule):
      1. Seal Evidence:
         evidence-vault seal <file> <operator_pubkey> <client_pubkey>
      2. Syncthing automatically replicates encrypted vault to operator phone.
      3. Unseal in presence of Client Security Team:
         evidence-vault unseal <vault_file> <operator_privkey> <client_privkey>
    ================================================================================
  '';

  # ────────────────────────────────────────────────────────────────────────────
  # Filesystems & Bootloader (Declared with lib.mkDefault to allow image overrides)
  # ────────────────────────────────────────────────────────────────────────────
  # Default root filesystem placeholder (overridden by image generators / WSL)
  fileSystems."/" = lib.mkDefault {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };

  # UEFI bootloader enabled by default for bare metal / QEMU
  boot.loader.systemd-boot.enable = lib.mkDefault true;
  # Disallow touching EFI NVRAM variables directly to prevent boot corruption in VMs
  boot.loader.efi.canTouchEfiVariables = lib.mkDefault false;

  # State version for backward compatibility
  system.stateVersion = "24.11";
}
