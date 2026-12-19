{ pkgs, ... }:

{
  imports = [ ./zsh.nix ];
  home.stateVersion = "26.05";
  home.packages = [ pkgs.fzf ];
  programs.starship.enable = true;

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    config.global.load_dotenv = true;
    nix-direnv.enable = true;
  };

  programs.eza = {
    enable = true;
    package = null;
    enableZshIntegration = true;
    colors = "auto";
    icons = "auto";
    git = true;
  };
}
