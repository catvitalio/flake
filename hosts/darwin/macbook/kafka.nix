{
  config,
  lib,
  pkgs,
  ...
}:

let
  home = config.users.users.${config.system.primaryUser}.home;
  dataDir = "${home}/.local/share/kafka";
  kafka = pkgs.apacheKafka;

  # Keep the single-node KRaft defaults, with persistent broker storage.
  serverConfig = pkgs.runCommand "kafka-server.properties" { } ''
    substitute ${kafka}/config/server.properties "$out" \
      --replace-fail 'log.dirs=/tmp/kraft-combined-logs' ${lib.escapeShellArg "log.dirs=${dataDir}"}
  '';

  # Keep Homebrew's command names, e.g. kafka-topics instead of kafka-topics.sh.
  cli = pkgs.runCommand "kafka-cli" { } ''
    mkdir -p "$out/bin"
    for script in ${kafka}/bin/*.sh; do
      ln -s "$script" "$out/bin/$(basename "$script" .sh)"
    done
  '';
in
{
  environment.systemPackages = [ cli ];

  launchd.user.agents.kafka = {
    environment.LOG_DIR = "${home}/Library/Logs/kafka";
    serviceConfig.KeepAlive = true;
    script = ''
      set -eu
      umask 077
      storage=${kafka}/bin/kafka-storage.sh
      if [[ ! -f ${lib.escapeShellArg dataDir}/meta.properties ]]; then
        "$storage" format --standalone --cluster-id "$("$storage" random-uuid)" --config ${serverConfig}
      fi
      exec ${kafka}/bin/kafka-server-start.sh ${serverConfig}
    '';
  };
}
