{ config, lib, ... }:

{
  home-manager.users.${config.my.user}.programs.zsh = {
    enable = true;
    dotDir = config.users.users.${config.my.user}.home;
    enableCompletion = false;
    history = {
      size = config.programs.zsh.histSize;
      append = true;
      share = false;
    };
    sessionVariables.HOMEBREW_CASK_OPTS = "--no-quarantine";
    initContent = lib.mkBefore ''
      eval "$(${config.homebrew.prefix}/bin/brew shellenv zsh)"
    '';
  };
}
