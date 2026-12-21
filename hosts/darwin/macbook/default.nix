{ pkgs, ... }:
{
  imports = [
    ../../../dots/ghostty.nix
    ./kafka.nix
    ./postgresql.nix
    ./redis.nix
  ];

  fonts.packages = [ pkgs.maple-mono.NF-unhinted ];

  homebrew.casks = [
    "alt-tab"
    "bitwarden"
    "codex"
    "karabiner-elements"
    "lulu"
    "mac-mouse-fix"
    "middle"
    "raycast"
    "rectangle"
    "sentry-cli"
    "sketch"
    "spotify"
    "steam"
    "telegram"
    "tor-browser"
    "wordcraft"
  ];

  environment.systemPackages = with pkgs; [
    # CLI
    android-tools
    gh
    glab
    ngrok
    nodejs_26
    pgcli
    pi-coding-agent
    pipenv
    pre-commit
    python315
    python3Packages.ipython
    uv
    yt-dlp

    # GUI
    bruno-bin
    chatgpt
    discord
    firefox-bin
    ghostty-bin
    iloader
    orbstack
    transmission_4-mac
  ];
}
