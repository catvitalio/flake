<div align="center"><img src="assets/logo.png" width="300px"></div>

# Overview

This flake configures two NixOS machines and a Mac. Each host loads [shared settings](hosts/default.nix), the defaults for [NixOS](hosts/nixos/default.nix) or [Darwin](hosts/darwin/default.nix), and its own configuration. [inventory](inventory) holds device and network settings. Only devices with a `wireguard` entry become peers of homelab.

The [shared Zsh profile](dots/zsh.nix) enables direnv and mise on every host. Use direnv for Nix development shells and dotenv files, and mise for tool versions and Python virtual environments. Avoid managing the same environment with both tools.

Run `just check` to check formatting and evaluate every host and exported package without building or deploying. With only Nix installed, run `nix shell --inputs-from . nixpkgs#just nixpkgs#nixfmt -c just check`. Both commands need access to the private flake input.

# Hosts

## homelab

<div align="center"><a href="assets/hosts/homelab.png"><img src="assets/hosts/homelab.png" alt="Jonsbo N5" width="240"></a></div>

### Hardware
- Ryzen 5 PRO 4650G
- B550 Aorus Elite V2
- 48GB RAM
- 256GB SSD
- Sipeed NanoKVM PCIe
- Jonsbo N5 Case

### Solutions
- **Vaultwarden** - Bitwarden-compatible password manager
- **Wireguard** - VPN with split tunneling for work/home/censored services
- **singbox** - Hysteria2 proxy for censored domains/ip
- **dnsmasq** - dnsmasq DNS server for custom local domains
- **Adguard Home** - DNS server for ad-blocking / DoH
- **restic** - Automated backup solution
- **nginx** - Reverse proxy
- **Homepage** - Dashboard for all self-hosted services
- **Nightly build** - Pre-builds the steam configuration from `main` every night at 5:00; the SteamOS update button on the steam machine pulls and applies it
- **SideStore reflector** - NAT loopback reflector so the iPhone re-signs sideloaded apps through the always-on WireGuard tunnel instead of StosVPN

## steam

<div align="center"><a href="assets/hosts/steam.png"><img src="assets/hosts/steam.png" alt="Lian Li A3-mATX Wood Edition" width="240"></a></div>

### Hardware
- Ryzen 5 7500f
- Sapphire NITRO+ B850M WIFI
- 32GB RAM
- 2TB SSD for NixOS / 1TB SSD for Windows 11
- Radeon 9070XT
- Lian Li A3 Case
- UGREEN DP-134 for HDMI-CEC support

### Solutions
- **Jovian** - SteamOS-like config for NixOS
- **Wireguard** - VPN for connecting to homelab
- **CachyOS Proton** - custom Proton with FSR4 support
- **CachyOS kernel** - custom kernel with HDMI-DP dongle support
- **LACT** - AMD GPU overclocking
- **HDMI-CEC** - for waking up TV from sleep
- **lanzaboote** - secure boot

## macbook

<div align="center"><a href="assets/hosts/macbook.png"><img src="assets/hosts/macbook.png" alt="MacBook Air M1 (2020)" width="240"></a></div>

### Hardware
- Apple MacBook Air 2020
- M1
- 16GB RAM
- 512GB SSD

### Solutions
- **nix-darwin** - macOS system configuration with Determinate Nix
- **Home Manager** - User settings for Ghostty and Zsh integrations
- **OrbStack** - Zsh integration for containers and Linux machines
- **PostgreSQL 18** - Local database server for development

## Installation

Disk partitioning (example for steam machine):
```bash
sudo nix --extra-experimental-features "nix-command flakes" run github:nix-community/disko -- --mode zap_create_mount hosts/nixos/steam/disko.nix
```

Add personal ssh keys for secrets:
```bash
cp {ssh-key-name} /root/.ssh/{ssh-key-name}
sudo chmod 500 /root/.ssh/{ssh-key-name}
```

Installing the system:
```bash
sudo nixos-install --flake .#steam
```
