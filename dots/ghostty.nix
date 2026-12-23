{ config, pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ghostty-bin ];
  fonts.packages = [ pkgs.maple-mono.NF-unhinted ];

  home-manager.users.${config.my.user}.programs.ghostty = {
    enable = true;
    package = null;
    enableZshIntegration = true;

    settings = {
      font-family = "Maple Mono NF";
      font-size = 16;
      macos-option-as-alt = true;
      macos-titlebar-style = "tabs";
      theme = "obscure";
    };

    themes.obscure = {
      background = "#161617";
      foreground = "#c9c7cd";
      cursor-color = "#c9c7cd";
      cursor-text = "#27272a";
      selection-background = "#3b3b3e";
      selection-foreground = "#c9c7cd";
      palette = [
        "0=#27272a"
        "1=#c45570"
        "2=#90b99f"
        "3=#bc9781"
        "4=#6a8cbc"
        "5=#8787bf"
        "6=#85b5ba"
        "7=#c9c7cd"
        "8=#353539"
        "9=#d17286"
        "10=#9dc6ac"
        "11=#ebc4ad"
        "12=#a6b6e9"
        "13=#b9aeda"
        "14=#99c9ce"
        "15=#c9c7cd"
      ];
    };
  };
}
