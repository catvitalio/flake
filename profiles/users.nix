{
  config,
  lib,
  pkgs,
  ...
}:

{
  options.my.user = lib.mkOption {
    type = lib.types.str;
    default = "v";
    description = "The interactive user this host is set up for.";
  };

  config = {
    programs.zsh = {
      enable = true;
      enableGlobalCompInit = false; # Home Manager runs compinit.
    };
    environment.systemPackages = [ pkgs.eza ];
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "before-home-manager";
      users.${config.my.user} = import ./home;
    };
  };
}
