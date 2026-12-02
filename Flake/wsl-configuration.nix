# Flake/wsl-configuration.nix
#
# ==============================================================================
# Sovereign Penetration Testing Fleet for Windows (NixOS-WSL)
# ==============================================================================
# Seamlessly runs the complete HermesAgent & Pentest toolchain on Windows 10/11
# inside WSL2 with zero virtualization overhead.
# ==============================================================================

{ config, pkgs, lib, ... }:

{
  # ────────────────────────────────────────────────────────────────────────────
  # Inherit Base Pentest Appliance Configuration
  # ────────────────────────────────────────────────────────────────────────────
  # Imports all security packages, evidence vault script, A2A daemon, and user settings
  imports = [
    ./configuration.nix
  ];

  # ────────────────────────────────────────────────────────────────────────────
  # Windows Subsystem for Linux (WSL2) Specific Integrations
  # ────────────────────────────────────────────────────────────────────────────
  wsl = {
    # Activate NixOS-WSL integration service
    enable = true;

    # Set default user when opening a WSL terminal session
    defaultUser = "colleague";

    # Automatically generate Windows Start Menu shortcuts for GUI applications
    startMenuLaunchers = true;

    # Interoperability settings allowing execution of Windows binaries
    interop = {
      # Include Windows host %PATH% in Linux environment (enables explorer.exe, code.exe)
      includePath = true;
    };
  };

  # ────────────────────────────────────────────────────────────────────────────
  # WSL Bootloader & Networking Overrides
  # ────────────────────────────────────────────────────────────────────────────
  # Disable systemd-boot: WSL2 uses Microsoft's custom virtual init and kernel loader
  boot.loader.systemd-boot.enable = lib.mkForce false;

  # Disable internal Linux firewall: Windows host firewall manages boundary security
  networking.firewall.enable = lib.mkForce false;
}
