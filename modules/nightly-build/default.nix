{
  lib,
  config,
  pkgs,
  ...
}:
# Nightly NixOS pre-builds for remote machines, both ends of the flow.
#
# `builder` pulls the latest flake from the repo (flake.lock is bumped by GitHub
# Actions) and builds the target's configuration locally, keeping the result as
# a GC root under /var/lib/nightly-build/<name>/result. The target machine is
# NOT woken.
#
# `updater` runs on that target and picks the build up itself: it reads the
# result symlink over SSH and copies the closure from the build host's store.
# The builder and updater share the result path. The SteamOS adapter uses
# the updater's service names and state directory.
let
  cfg = config.my.nightlyBuild;

  resultLink = name: "/var/lib/nightly-build/${name}/result";
  stateDir = name: "/var/lib/nixos-remote-update/${name}";
  unit = name: suffix: "nixos-remote-update-${name}${suffix}";

  builderOptions = name: {
    enable = lib.mkEnableOption "nightly builds of ${name} on this machine";

    configuration = lib.mkOption {
      type = lib.types.str;
      default = name;
      description = "nixosConfigurations attribute to build.";
    };
    repo = lib.mkOption {
      type = lib.types.str;
      default = "git@github.com:catvitalio/flake.git";
      description = "Flake repository to pull before building.";
    };
    onCalendar = lib.mkOption {
      type = lib.types.str;
      default = "*-*-* 05:00:00 Asia/Krasnoyarsk";
      description = "systemd calendar expression for the build.";
    };
    substituters = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra binary caches the target configuration relies on.";
    };
    trustedPublicKeys = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Public keys for the extra binary caches.";
    };
  };

  updaterOptions = {
    enable = lib.mkEnableOption "picking up nightly builds made for this machine";

    builderHost = lib.mkOption {
      type = lib.types.str;
      description = "Address of the machine that builds this configuration.";
    };
    user = lib.mkOption {
      type = lib.types.str;
      description = "Session user allowed to start the update units via polkit.";
    };
    steamosButton = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Wire the SteamOS "Check for updates" button to these units by replacing
        Jovian's holo-update stub. Only meaningful on a Jovian host.
      '';
    };
  };

  hostType = lib.types.submodule (
    { name, ... }:
    {
      options = {
        builder = lib.mkOption {
          type = lib.types.submodule { options = builderOptions name; };
          default = { };
          description = "Build ${name} on this machine on a schedule.";
        };
        updater = lib.mkOption {
          type = lib.types.submodule { options = updaterOptions; };
          default = { };
          description = "Pick up builds of ${name} made elsewhere.";
        };
      };
    }
  );

  builders = lib.filterAttrs (_: host: host.builder.enable) cfg;
  updaters = lib.filterAttrs (_: host: host.updater.enable) cfg;

in
{
  options.my.nightlyBuild = lib.mkOption {
    default = { };
    type = lib.types.attrsOf hostType;
    description = "Machines pre-built on a nightly schedule, and the picking up of those builds.";
  };

  config = lib.mkMerge [
    (import ./builder.nix {
      inherit lib pkgs;
      inherit builders resultLink;
    })
    (import ./updater.nix {
      inherit lib pkgs;
      inherit updaters resultLink;
      inherit stateDir unit;
    })
    (import ./steamos.nix {
      inherit lib pkgs;
      inherit updaters stateDir unit;
    })
  ];
}
