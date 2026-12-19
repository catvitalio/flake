{
  config,
  pkgs,
  pkgsUnstable,
  ...
}:

{
  imports = [ ../../profiles/users.nix ];
  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;
  system.primaryUser = config.my.user;
  users.users.${config.my.user}.home = "/Users/${config.my.user}";

  # Determinate Nix manages the daemon and its configuration.
  nix.enable = false;

  homebrew = {
    enable = true;
    enableZshIntegration = true;
  };

  environment.systemPackages = with pkgs; [
    config.services.postgresql.package.pg_config
    pkgsUnstable.uv
    pre-commit
    python315
    cargo
    rustc
    rustfmt
    clippy
    ghostty-bin
  ];

  services.postgresql =
    let
      user = config.system.primaryUser;
    in
    {
      enable = true;
      package = pkgs.postgresql_18;
      dataDir = "${config.users.users.${user}.home}/.local/share/postgresql/18";
      authentication = "local all postgres peer map=admin";
      identMap = "admin ${user} postgres";
    };

  home-manager.users.${config.my.user} = import ./home.nix;
}
