{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;
    enableCompletion = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    defaultKeymap = "emacs";
    sessionVariables.EDITOR = "nvim";
    shellAliases = {
      vim = "nvim";
      cat = "bat";
    };
    history = {
      size = 50000;
      append = true;
      share = false;
    };
    initContent = lib.mkMerge [
      (lib.mkBefore "fpath=(${config.home.path}/share/zsh/site-functions $fpath)")
      (lib.mkOrder 600 ''
        source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      '')
      (lib.mkOrder 1100 ''
        bindkey '^[[A' history-beginning-search-backward
        bindkey '^[[B' history-beginning-search-forward
        bindkey '^[OA' history-beginning-search-backward
        bindkey '^[OB' history-beginning-search-forward
      '')
    ];
  };
}
