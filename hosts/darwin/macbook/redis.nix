{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.users.users.${config.system.primaryUser}.home;
  redis = config.services.redis;
in
{
  services.redis = {
    enable = true;
    bind = "127.0.0.1 -::1";
    dataDir = "${home}/.local/share/redis";
  };

  # Create the user-owned directory before Redis opens it. Referencing the
  # generated config also restarts the agent when the Redis settings change.
  launchd.user.agents.redis.command = lib.mkForce (
    pkgs.writeShellScript "redis-start" ''
      set -eu
      mkdir -p -m 700 ${lib.escapeShellArg redis.dataDir}
      exec ${redis.package}/bin/redis-server ${config.environment.etc."redis.conf".source}
    ''
  );
}
