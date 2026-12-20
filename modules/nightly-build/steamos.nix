{
  lib,
  pkgs,
  updaters,
  stateDir,
  unit,
}:
let
  # Replaces Jovian's holo-update stub inside the Steam FHS environment. Runs
  # as the session user; delegates to the root units above.
  #
  # steamos-update exit codes: 0 update applied, 1 error, 7 no update,
  # 8 reboot needed.
  steamosScript =
    name:
    let
      service = unit name;
    in
    pkgs.writeShellScript "steamos-update" ''
      export PATH=/run/current-system/sw/bin:$PATH
      echo "steamos-update called with: $*" | systemd-cat -t nixos-updater

      # Steam passes extra flags (e.g. --supports-duplicate-detection), so look
      # for "check" anywhere in the arguments, not just in $1.
      # Steam only understands 0 (update available) / 7 (up to date) from a
      # check call — returning 8 here makes the UI show a generic update error
      # after every successfully applied update that changed the kernel.
      if case " $* " in *" check "*) true ;; *) false ;; esac then
        systemctl start ${service "-check"}.service || exit 1
        latest=$(cat ${stateDir name}/latest 2>/dev/null) || exit 1
        [ -n "$latest" ] || exit 1
        if [ "$latest" = "$(readlink /run/current-system)" ]; then
          exit 7
        fi
        exit 0
      fi

      # Only an explicit press of the Update button passes
      # --enable-duplicate-detection; Steam's background update loop calls the
      # same command with --supports-duplicate-detection alone and expects
      # SteamOS staging semantics — for those, just prefetch the closure so the
      # real Update is instant, but never switch on our own.
      if case " $* " in *" --enable-duplicate-detection "*) true ;; *) false ;; esac then
        systemctl start ${service ""}.service || exit 1
        if [ "$(readlink /run/booted-system/kernel)" != "$(readlink /nix/var/nix/profiles/system/kernel)" ]; then
          exit 8
        fi
        exit 0
      fi

      systemctl start ${service "-prefetch"}.service || exit 1
      exit 0
    '';
in
{
  nixpkgs.overlays = lib.mapAttrsToList (
    name: _:
    (_: prev: {
      jovianPackages = prev.jovianPackages.overrideScope (
        _: prevJovian: {
          jovian-stubs = prevJovian.jovian-stubs.overrideAttrs (old: {
            buildCommand = old.buildCommand + ''
              install -D -m 755 ${steamosScript name} $out/bin/holo-update
              install -D -m 755 ${steamosScript name} $out/bin/steamos-polkit-helpers/steamos-update
            '';
          });
        }
      );
    })
  ) (lib.filterAttrs (_: host: host.updater.steamosButton) updaters);
}
