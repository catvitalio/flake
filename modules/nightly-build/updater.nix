{
  lib,
  pkgs,
  updaters,
  resultLink,
  stateDir,
  unit,
}:
let
  switch = pkgs.writeShellScript "switch-system" (builtins.readFile ./switch.sh);

  services =
    name: host:
    let
      updater = host.updater;
      service = unit name;
      dir = stateDir name;
      remote = "root@${updater.builderHost}";
      resolve = ''
        set -eu
        export NIX_SSHOPTS="-o ConnectTimeout=10 -o BatchMode=yes -o StrictHostKeyChecking=accept-new"
        latestBuild() {
          local path
          path=$(ssh $NIX_SSHOPTS ${remote} readlink ${resultLink name}) || return 1
          case "$path" in
            /nix/store/*) echo "$path" ;;
            *) echo "unexpected result path: $path" >&2; return 1 ;;
          esac
        }
      '';

      # A new result can replace the last GC root between readlink and copy.
      # Retry once, only if the builder has actually published a new path.
      fetch = ''
        ${resolve}
        copyBuild() {
          nix copy --no-check-sigs --from ssh://${remote} "$1"
        }
        latest=$(latestBuild)
        if ! copyBuild "$latest"; then
          previous=$latest
          latest=$(latestBuild)
          [ "$latest" != "$previous" ] || exit 1
          copyBuild "$latest"
        fi
      '';

      updateService = description: script: {
        inherit description script;
        path = [
          pkgs.nix
          pkgs.openssh
        ];
        serviceConfig = {
          Type = "oneshot";
          TimeoutStartSec = "60min";
        };
      };
    in
    {
      "${service "-check"}" = updateService "Fetch the latest nightly build path for ${name}" ''
        ${resolve}
        latest=$(latestBuild)
        mkdir -p ${dir}
        echo "$latest" > ${dir}/latest.tmp
        mv -f ${dir}/latest.tmp ${dir}/latest
      '';
      "${service "-prefetch"}" = updateService "Prefetch the latest nightly build for ${name}" fetch;
      "${service ""}" = updateService "Apply the latest nightly build for ${name}" ''
        ${fetch}
        # Activation may replace this service. Let the switch finish independently.
        exec systemd-run --collect --wait --quiet ${switch} "$latest"
      '';
    };
in
{
  systemd.services = lib.mkMerge (lib.mapAttrsToList services updaters);
  security.polkit.extraConfig = lib.concatStrings (
    lib.mapAttrsToList (
      name: host:
      let
        service = unit name;
        allowed = map (s: ''action.lookup("unit") == "${service s}.service"'') [
          "-check"
          ""
          "-prefetch"
        ];
      in
      ''
        polkit.addRule(function(action, subject) {
          if (action.id == "org.freedesktop.systemd1.manage-units" &&
              subject.user == "${host.updater.user}" &&
              action.lookup("verb") == "start" &&
              (${lib.concatStringsSep " ||\n       " allowed})) {
            return polkit.Result.YES;
          }
        });
      ''
    ) updaters
  );
}
