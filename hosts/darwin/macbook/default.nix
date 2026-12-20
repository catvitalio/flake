{
  config,
  pkgs,
  pkgsUnstable,
  ...
}:

{
  imports = [
    ../../../dots/ghostty.nix
    ../../../dots/orbstack.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;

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
}
