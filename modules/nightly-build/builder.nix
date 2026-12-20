{
  lib,
  pkgs,
  builders,
  resultLink,
}:
let
  buildScript =
    name: host:
    let
      dir = builtins.dirOf (resultLink name);
      checkout = "${dir}/flake";
      builder = host.builder;
    in
    pkgs.writeShellScript "nightly-build-${name}" ''
      set -eu
      PATH=${
        lib.makeBinPath [
          pkgs.coreutils
          pkgs.git
          pkgs.openssh
          pkgs.nix
        ]
      }:$PATH

      # Retry the fetch: a transient DNS/network hiccup at 5:00 used to kill
      # the whole night's build (2026-09-17..19 all failed on resolution).
      fetched=0
      for i in 1 2 3; do
        if [ -d ${checkout}/.git ]; then
          git -C ${checkout} fetch origin main && fetched=1 && break
        else
          mkdir -p ${checkout}
          git clone --branch main ${builder.repo} ${checkout} && fetched=1 && break
        fi
        echo "fetch attempt $i failed, retrying in 60s"
        sleep 60
      done
      [ "$fetched" = 1 ] || exit 1
      git -C ${checkout} reset --hard origin/main
      echo "flake at $(git -C ${checkout} rev-parse --short HEAD)"

      nix build \
        --out-link ${resultLink name} \
        ${
          lib.optionalString (
            builder.substituters != [ ]
          ) "--option extra-substituters '${lib.concatStringsSep " " builder.substituters}'"
        } \
        ${
          lib.optionalString (
            builder.trustedPublicKeys != [ ]
          ) "--option extra-trusted-public-keys '${lib.concatStringsSep " " builder.trustedPublicKeys}'"
        } \
        "${checkout}#nixosConfigurations.${builder.configuration}.config.system.build.toplevel"
      echo "built $(readlink ${resultLink name})"

      # Overwriting the out-link dropped the previous build's GC root; collect
      # everything unrooted so old builds don't pile up on disk.
      nix store gc --quiet
    '';
in
{
  systemd.services = lib.mapAttrs' (
    name: host:
    lib.nameValuePair "nightly-build-${name}" {
      description = "Nightly NixOS build for ${name}";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      environment.HOME = "/root";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = buildScript name host;
        TimeoutStartSec = "180min";
      };
    }
  ) builders;

  systemd.timers = lib.mapAttrs' (
    name: host:
    lib.nameValuePair "nightly-build-${name}" {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = host.builder.onCalendar;
        Persistent = false;
      };
    }
  ) builders;
}
