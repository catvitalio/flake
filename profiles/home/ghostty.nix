{ config, ... }:

{
  home-manager.users.${config.my.user}.programs.ghostty = {
    enable = true;
    package = null;
    enableZshIntegration = true;
  };
}
