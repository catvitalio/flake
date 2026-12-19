{ lib, ... }:

{
  programs.mise = {
    enable = true;
    globalConfig.settings.python.uv_venv_auto = "source";
  };

  programs.ghostty = {
    enable = true;
    package = null;
    enableZshIntegration = true;
  };

  programs.zsh = {
    sessionVariables.HOMEBREW_CASK_OPTS = "--no-quarantine";
    siteFunctions = {
      clear-dns = ''
        sudo dscacheutil -flushcache
        sudo killall -HUP mDNSResponder
      '';
    };
    initContent = lib.mkBefore ''
      [[ -r ~/.orbstack/shell/init.zsh ]] && source ~/.orbstack/shell/init.zsh
    '';
  };
}
