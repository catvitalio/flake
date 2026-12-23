{ pkgs, ... }:
{
  imports = [
    ../../../dots/ghostty.nix
    ./kafka.nix
    ./postgresql.nix
    ./redis.nix
  ];

  fonts.packages = [ pkgs.maple-mono.NF-unhinted ];

  homebrew = {
    taps = [ "yuccastream/tap" ];
    casks = [
      "alt-tab"
      "bitwarden"
      "codex"
      "antigravity-cli"
      "firefox"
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
      "yuccastream/tap/tuna"
    ];
  };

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
    ghostty-bin
    iloader
    orbstack
    transmission_4-mac
  ];
}
