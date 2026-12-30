{
  config,
  devices,
  lib,
  pkgs,
  secrets,
  ...
}:

{
  imports = [
    ./wake/tv.nix
    ./wake/controller.nix
    ./lact.nix
    ./decky
    ./hardware.nix
    ./secureboot.nix
    ./disko.nix
    ./fix
    ./gnome
    ./windows.nix
    ./wireguard.nix
  ];

  networking = {
    networkmanager = {
      enable = true;
      # NetworkManager drops managed interfaces on PrepareForSleep before
      # sleep.target starts, leaving tv-off.service without network to reach
      # the TV over ADB. Let dhcpcd manage enp7s0 instead so it stays up until
      # the kernel suspends.
      unmanaged = [ "enp7s0" ];
    };
    interfaces.enp7s0.useDHCP = true;
    firewall.enable = false;
  };

  age.secrets.wireguardSteamKey = {
    file = "${secrets}/wireguardSteamKey.age";
    mode = "400";
    owner = "root";
    group = "root";
  };

  jovian = {
    hardware.has.amd.gpu = true;
    hardware.amd.gpu.enableBacklightControl = false;
    steamos.useSteamOSConfig = true;
    steamos.enableHdmiCecIntegration = false;
    steam = {
      enable = true;
      autoStart = true;
      user = config.my.user;
      desktopSession = "gnome";
      environment = {
        STEAM_EXTRA_COMPAT_TOOLS_PATHS =
          lib.makeSearchPathOutput "steamcompattool" ""
            config.programs.steam.extraCompatPackages;
      };
    };
  };

  my.nightlyBuild.steam.updater = {
    enable = true;
    builderHost = devices.homelab.lanIp;
    user = config.my.user;
    steamosButton = true;
  };

  programs.steam.extraCompatPackages = [ pkgs.proton-cachyos-bin_x86_64_v3 ];

  environment.systemPackages = with pkgs; [
    wget
    firefox
    telegram-desktop
    bitwarden-desktop
    transmission_4-gtk
  ];
}
