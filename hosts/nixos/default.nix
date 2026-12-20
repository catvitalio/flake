{
  config,
  pkgs,
  secrets,
  agenix-cli,
  ...
}:

let
  user = config.my.user;
  authorizedKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBf43Z9OMTqpOs2ncg0TUmEJmHN24HERiAirRSWInFpW catvitalio@gmail.com";
in
{
  imports = [
    ../../modules/generations.nix
    ../../modules/nightly-build
  ];

  time.timeZone = "Asia/Krasnoyarsk";
  i18n = {
    defaultLocale = "en_US.UTF-8";
    supportedLocales = [
      "C.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "ru_RU.UTF-8/UTF-8"
    ];
  };

  environment.systemPackages = [
    pkgs.age
    agenix-cli
  ];

  age = {
    identityPaths = [ "/root/.ssh/id_ed25519" ];
    secrets.vPass = {
      file = "${secrets}/vPass.age";
      mode = "400";
      owner = "root";
      group = "root";
    };
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
  };
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  users.users = {
    ${user} = {
      isNormalUser = true;
      description = user;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
        "users"
        "input"
      ];
      shell = pkgs.zsh;
      hashedPasswordFile = config.age.secrets.vPass.path;
      openssh.authorizedKeys.keys = [
        authorizedKey
      ];
    };
    root = {
      shell = pkgs.zsh;
      openssh.authorizedKeys.keys = [
        authorizedKey
      ];
    };
  };

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      user
      "root"
    ];
  };
  nixpkgs.config.allowUnfree = true;
}
