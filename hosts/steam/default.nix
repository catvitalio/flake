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
    ../../modules/nightly-build.nix
    ../../profiles/age.nix
    ../../profiles/common.nix
    ../../profiles/locale.nix
    ../../profiles/ssh.nix
    ../../profiles/nvim.nix
    ../../profiles/users/nixos.nix
    ../../profiles/generations.nix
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
    networkmanager.enable = true;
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
        LOW_LATENCY_LAYER = "1";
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

  hardware.graphics.extraPackages = [ pkgs.low-latency-layer ];

  environment.systemPackages = with pkgs; [
    wget
    firefox
    telegram-desktop
    bitwarden-desktop
    transmission_4-gtk
  ];

  system.stateVersion = "26.05";
}
