{
  pkgs,
  pkgsUnstable,
  ...
}:
{
  imports = [
    ../../../dots/ghostty.nix
    ../../../dots/orbstack.nix
    ./kafka.nix
    ./postgresql.nix
    ./redis.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;

  fonts.packages = [ pkgs.maple-mono.NF-unhinted ];

  homebrew.casks = [
    "alt-tab"
    "bitwarden"
    "bruno"
    "chatgpt"
    "codex"
    "discord"
    "firefox"
    "iloader"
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
    "transmission"
    "wordcraft"
  ];

  environment.systemPackages = with pkgs; [
    android-tools
    gh
    ghostty-bin
    glab
    ngrok
    nodejs_26
    orbstack
    pgcli
    pi-coding-agent
    pipenv
    pre-commit
    python315
    python3Packages.ipython
    pkgsUnstable.uv
    yt-dlp
  ];
}
