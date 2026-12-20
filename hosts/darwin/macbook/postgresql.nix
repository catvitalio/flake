{ config, pkgs, ... }:

let
  user = config.system.primaryUser;
in
{
  environment.systemPackages = [ config.services.postgresql.package.pg_config ];

  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    dataDir = "${config.users.users.${user}.home}/.local/share/postgresql/18";
    authentication = "local all postgres peer map=admin";
    identMap = "admin ${user} postgres";
  };
}
