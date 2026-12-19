{
  config,
  pkgs,
  pkgsUnstable,
  ...
}:

{
  imports = [
    ../../profiles/users/darwin.nix
    ../../profiles/zsh/darwin.nix
    ../../profiles/home
    ../../profiles/home/direnv.nix
    ../../profiles/home/ghostty.nix
    ../../profiles/home/mise.nix
    ../../profiles/home/orbstack.nix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.stateVersion = 6;

  homebrew.enable = true;

  environment.systemPackages = with pkgs; [
    config.services.postgresql.package.pg_config
    pkgsUnstable.uv
    pre-commit
    python315
    cargo
    rustc
    rustfmt
    clippy
    neovim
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
