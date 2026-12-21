{
  lib,
  pkgs,
  nvim-config,
  ...
}:

let
  # On Darwin, let Homebrew add its completion directories to fpath before compinit.
  afterHomebrew = if pkgs.stdenv.hostPlatform.isDarwin then lib.mkAfter else lib.id;
in
{
  environment.systemPackages = with pkgs; [
    bat
    eza
    fastfetch
    fzf
    git
    htop
    just
    mise
    nvim-config.packages.${pkgs.stdenv.hostPlatform.system}.default
    starship
    usage # Required by mise completions.
  ];

  environment.variables = {
    EDITOR = "nvim";
    MISE_PYTHON_UV_VENV_AUTO = "source";
  };

  programs.direnv = {
    enable = true;
    settings.global.load_dotenv = true;
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableGlobalCompInit = false;
    histSize = 50000;

    promptInit = ''
      # NixOS sets its default aliases after interactiveShellInit.
      alias vim=nvim
      alias cat=bat
      alias eza='eza --icons auto --color auto --git'
      alias ls=eza
      alias ll='eza -l'
      alias la='eza -a'
      alias lla='eza -la'
      alias lt='eza --tree'

      eval "$(${lib.getExe pkgs.starship} init zsh)"
    '';

    interactiveShellInit = afterHomebrew ''
      bindkey -e
      bindkey '^[[A' history-beginning-search-backward
      bindkey '^[[B' history-beginning-search-forward
      bindkey '^[OA' history-beginning-search-backward
      bindkey '^[OB' history-beginning-search-forward

      setopt APPEND_HISTORY HIST_IGNORE_SPACE NO_SHARE_HISTORY

      eval "$(${lib.getExe pkgs.mise} activate zsh)"

      # fzf-tab must load after compinit and before the other widgets.
      autoload -Uz compinit && compinit
      source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
      source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
    '';
  };
}
