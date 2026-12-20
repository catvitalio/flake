{
  pkgs,
  devices,
  network,
  ...
}:

{
  imports = [
    ../../../modules/reverse-proxy.nix
    ../../../modules/sidestore-reflector.nix
    ./nginx.nix
    ./age.nix
    ./disko.nix
    ./hardware.nix
    ./wireguard.nix
    ./singbox.nix
    ./dns.nix
    ./homepage.nix
    ./home-assistant.nix
    ./vaultwarden.nix
    ./restic.nix
  ];

  my.reverseProxy.ip = devices.homelab.wireguard.ip;

  my.nightlyBuild.steam.builder = {
    enable = true;
    substituters = [ "https://nyx-cache.chaotic.cx/" ];
    trustedPublicKeys = [ "nyx-cache.chaotic.cx:dJxTrgMC3V3cFfyIiBQDQorG6k1LsqurH/srpMSq7qk=" ];
  };

  my.sidestoreReflector = {
    enable = true;
    phoneIp = devices.iphone.wireguard.ip;
  };

  system.stateVersion = "26.05";

  networking = {
    networkmanager = {
      enable = true;
      unmanaged = [ devices.homelab.lanInterface ];
    };
    firewall.enable = true;
    interfaces.${devices.homelab.lanInterface}.ipv4.addresses = [
      {
        address = devices.homelab.lanIp;
        inherit (network.lan) prefixLength;
      }
    ];
    defaultGateway = {
      address = network.lan.gateway;
      interface = devices.homelab.lanInterface;
    };
  };

  environment.systemPackages = with pkgs; [
    wget
    iproute2
    dig
    pciutils
    intel-gpu-tools
    tcpdump
  ];
}
