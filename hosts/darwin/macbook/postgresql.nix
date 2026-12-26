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
    authentication = ''
      local all postgres peer map=admin
      host all all 127.0.0.1/32 trust
      host all all ::1/128 trust
    '';
    identMap = "admin ${user} postgres";
  };
}
