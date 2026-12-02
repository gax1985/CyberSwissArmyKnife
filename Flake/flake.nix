# Flake/flake.nix
#
# ==============================================================================
# Sovereign Pentest Fleet & HermesAgent Colleague Evaluation Suite
# ==============================================================================
# Architecture:
# - Multi-Platform Operating System: Native NixOS, Windows 10/11 (WSL2), macOS (nix-darwin)
# - Ephemeral Jailed Developer Shells: PTES Stages 0-6 with Bubblewrap / POSIX isolation
# - Dual-Custody Forensic Evidence Vault: Shamir 2-of-2 + Rage + Syncthing
# - Multi-Format Virtualization Engine: ISO, Proxmox LXC, Docker OCI, OVA, VMDK, VHDX, QCOW2
# - Autonomous Agent2Agent (A2A v1.0) Gateway Protocol
# ==============================================================================

{
  # Human-readable summary of this flake's purpose across all architectures
  description = "Sovereign Pentest Fleet & HermesAgent Colleague Evaluation Suite (Multi-Platform)";

  # Upstream Git repository inputs pinned to specific revisions or tracking channels
  inputs = {
    # Nixpkgs unstable: Primary rolling package repository containing cutting-edge security tools
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # NixOS-WSL: Official community module providing deep systemd and Windows interop on WSL2
    nixos-wsl = {
      # Upstream source for the NixOS-WSL module repository
      url = "github:nix-community/NixOS-WSL";
      # Lock nixpkgs inside nixos-wsl to follow our root nixpkgs to prevent duplicate package sets
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # nix-darwin: Declarative system configuration manager for macOS (Darwin)
    nix-darwin = {
      # Upstream source for the nix-darwin repository
      url = "github:LnL7/nix-darwin";
      # Lock nixpkgs inside nix-darwin to follow our root nixpkgs
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Output attribute set defining system closures, packages, and development shells
  outputs = { self, nixpkgs, nixos-wsl, nix-darwin, ... }:
    let
      # Supported target hardware and kernel architectures
      # Note: x86_64-darwin is deprecated/removed in nixpkgs 26.11; Apple Silicon is aarch64-darwin
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ];

      # Helper function generating an attribute set for all supported target platforms
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in {
      # ────────────────────────────────────────────────────────────────────────
      # 1. Standalone NixOS Configurations (Baremetal, VMs, ISO, Hypervisors)
      # ────────────────────────────────────────────────────────────────────────
      nixosConfigurations = {
        # Standalone Baremetal / VM Appliance for colleagues
        pentest-colleague = nixpkgs.lib.nixosSystem {
          # Standard 64-bit x86 architecture used by PCs, ThinkPads, and Proxmox/ESXi VMs
          system = "x86_64-linux";
          # Core NixOS module importing the base pentest fleet configuration
          modules = [ ./configuration.nix ];
        };

        # Windows 10/11 WSL2 Target with systemd and Windows interop
        pentest-wsl = nixpkgs.lib.nixosSystem {
          # WSL2 runs on x86_64 Linux kernel
          system = "x86_64-linux";
          # Modules: NixOS-WSL integration + our tailored WSL configuration
          modules = [
            # Injects wsl.* options and custom WSL init scripts
            nixos-wsl.nixosModules.default
            # Applies firewall relaxation, systemd-boot suppression, and user defaults
            ./wsl-configuration.nix
          ];
        };
      };

      # ────────────────────────────────────────────────────────────────────────
      # 2. Standalone macOS Configurations (nix-darwin)
      # ────────────────────────────────────────────────────────────────────────
      darwinConfigurations = {
        # Apple Silicon Macs (M1/M2/M3/M4)
        pentest-darwin = nix-darwin.lib.darwinSystem {
          # 64-bit ARM architecture for modern Apple Silicon chips
          system = "aarch64-darwin";
          # Imports macOS-specific package declarations and shell configurations
          modules = [ ./darwin-configuration.nix ];
        };
      };

      # ────────────────────────────────────────────────────────────────────────
      # 3. Ephemeral Developer Shells with Sandboxed (Jailed) Hermes Agents
      # ────────────────────────────────────────────────────────────────────────
      devShells = forAllSystems (system:
        let
          # Instantiate nixpkgs for the evaluated system with unfree licenses permitted
          pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

          # Import our custom Jailed Hermes builder providing Bubblewrap / POSIX isolation
          jailedHermesBuilder = import ./JailedHermes.nix {
            inherit pkgs;
            inherit (pkgs) lib;
          };

          # Generic function to construct a stage-specific ephemeral developer shell
          mkShell = { name, soulFile, extraPkgs ? [] }:
            let
              # Build the sandboxed companion binary suite for this stage
              jailedSuite = jailedHermesBuilder.mkJailedHermes {
                inherit name soulFile;
              };
            in pkgs.mkShell {
              # Identifying name for the developer shell derivation
              name = "hermes-${name}-shell";

              # Packages injected into PATH when entering the developer shell
              buildInputs = [
                # The sandboxed jailed-hermes and hermes-workspace binaries
                jailedSuite
                # Version control
                pkgs.git
                # Terminal multiplexer
                pkgs.tmux
                # Interactive process, CPU, memory, and network monitor
                pkgs.btop
                # High-speed recursive regular expression search
                pkgs.ripgrep
                # Command-line JSON processor
                pkgs.jq
                # Universal HTTP client
                pkgs.curl
                # Modern, colored curl alternative with HTTP/2 and JSON defaults
                pkgs.curlie
                # Robust network file retrieval utility
                pkgs.wget
                # Modern Rust-based terminal workspace multiplexer
                pkgs.zellij
                # Pure Rust implementation of the Age encryption tool
                pkgs.rage
                # Shamir's Secret Sharing Scheme implementation for 2-of-2 split keys
                pkgs.ssss
                # Cryptographic library for AES-256-GCM payload encryption
                pkgs.openssl
              ]
              # Conditionally include bubblewrap on Linux systems (not available on Darwin)
              ++ (pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.bubblewrap ])
              # Append stage-specific packages (e.g. nmap, whois, gvm-tools)
              ++ extraPkgs;

              # Shell hook executed automatically upon entering the devshell
              shellHook = ''
                # Export current PTES stage identifier into environment
                export HERMES_STAGE="${name}"

                # Print human-friendly interactive greeting and instructions
                echo "================================================================================"
                echo "🛡️  HermesAgent Sandboxed Penetration Testing Shell: ${name}"
                echo "================================================================================"
                echo "   • Type 'jailed-hermes' to launch sandboxed agent with domain SOUL.md."
                echo "   • Type 'hermes-workspace' to launch multiplexed Zellij IDE split layout."
                echo "   • Memory Nexus: ~/.local/share/hermes/memories"
                echo "================================================================================"
              '';
            };
        in rec {
          # Default general-purpose devshell
          default = mkShell {
            name = "general";
            soulFile = ./Souls/general.md;
          };

          # PTES Stage 1: Passive Reconnaissance & OSINT
          recon = mkShell {
            name = "recon";
            soulFile = ./Souls/cyber-recon.md;
            extraPkgs = with pkgs; [ dnsutils whois ];
          };

          # PTES Stage 2: Active Network Scanning & Port Enumeration
          enum = mkShell {
            name = "enum";
            soulFile = ./Souls/cyber-enum.md;
            extraPkgs = with pkgs; [ nmap socat netcat-gnu tcpdump ];
          };

          # PTES Stage 3: Vulnerability Assessment & CVE Triage
          vuln = mkShell {
            name = "vuln";
            soulFile = ./Souls/cyber-vuln.md;
            extraPkgs = with pkgs; [ python3 ];
          };

          # PTES Stage 4: Controlled Exploitation & PoC Verification
          exploit = mkShell {
            name = "exploit";
            soulFile = ./Souls/cyber-exploit.md;
            extraPkgs = with pkgs; [ python3 ];
          };

          # PTES Stage 5: Post-Exploitation & Lateral Movement
          post-exploit = mkShell {
            name = "post-exploit";
            soulFile = ./Souls/cyber-post-exploit.md;
            extraPkgs = with pkgs; [ python3 ];
          };

          # PTES Stage 6: Digital Forensics & Dual-Custody Evidence Vault
          forensics = mkShell {
            name = "forensics";
            soulFile = ./Souls/cyber-forensics.md;
            extraPkgs = with pkgs; [ rage ssss openssl tpm2-tools ];
          };

          # Defensive Blue Team & Log Analysis
          blue-team = mkShell {
            name = "blue-team";
            soulFile = ./Souls/cyber-blue-team.md;
            extraPkgs = with pkgs; [ btop ripgrep jq tcpdump ];
          };

          # Purple Team Adversary Emulation
          purple-team = mkShell {
            name = "purple-team";
            soulFile = ./Souls/cyber-purple-team.md;
            extraPkgs = with pkgs; [ nmap python3 socat ];
          };

          # Cyber OSINT Footprinting (exposed as `osint`; `stasi-osint` kept as alias below)
          osint = mkShell {
            name = "osint";
            soulFile = ./Souls/stasi-cyber-osint.md;
            extraPkgs = with pkgs; [ dnsutils whois curl jq ];
          };

          # Backwards-compatible alias for the old shell name
          stasi-osint = osint;
        }
      );

      # ────────────────────────────────────────────────────────────────────────
      # 4. Native Upstream Multi-Format Image Packages
      # ────────────────────────────────────────────────────────────────────────
      packages = forAllSystems (system:
        let
          # Instantiate nixpkgs with unfree packages allowed
          pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };

          # Instantiate our base colleague system configuration for image extraction
          colleagueSystem = nixpkgs.lib.nixosSystem {
            inherit system;
            modules = [ ./configuration.nix ];
          };

          # Extract image derivations safely if built by nixos-generators or system.build
          images = colleagueSystem.config.system.build.images or {};
        in {
          # 1. Live Bootable Installer ISO
          iso = images.iso or null;

          # 2. Proxmox VE LXC Appliance (tar.xz)
          proxmox-lxc = images.proxmox-lxc or null;

          # 3. Docker / Podman OCI Container Image
          docker = images.oci or null;

          # 4. VirtualBox Appliance (OVA)
          virtualbox = images.virtualbox or null;

          # 5. VMware Workstation / ESXi Virtual Disk (VMDK)
          vmware = images.vmware or null;

          # 6. Microsoft Hyper-V Virtual Hard Disk (VHDX)
          hyperv = images.hyperv or null;

          # 7. QEMU / KVM Virtual Machine Disk (QCOW2)
          qcow = images.qemu or null;

          # 8. Raw Disk Image (Cloud / Direct write)
          raw = images.raw or null;

          # Default package output falls back to bootable ISO
          default = images.iso or null;
        }
      );
    };
}
