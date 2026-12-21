{ config, lib, ... }:

let
  user = config.my.user;
in
{
  nixpkgs.hostPlatform = lib.mkDefault "aarch64-darwin";
  system.stateVersion = 6;

  # Determinate Nix manages the daemon and its configuration.
  nix.enable = false;

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    onActivation.cleanup = "uninstall";
  };

  system.primaryUser = user;
  users.knownUsers = [ "root" ];
  users.users = {
    ${user}.home = "/Users/${user}";

    root = {
      uid = 0;
      gid = 0;
      shell = "/bin/zsh";
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "before-home-manager";
    users.${user} = {
      home.stateVersion = "26.11";

      programs.zsh = {
        enable = true;
        dotDir = config.users.users.${user}.home;
        enableCompletion = false;
        history = {
          size = config.programs.zsh.histSize;
          append = true;
          share = false;
        };
      };
    };
  };
}
