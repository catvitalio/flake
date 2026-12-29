{
  config,
  lib,
  options,
  ...
}:

let
  limit = toString config.my.generationLimit;
  nixBin =
    if config.nix.enable then "${config.nix.package}/bin" else "/nix/var/nix/profiles/default/bin";
in
{
  options.my.generationLimit = lib.mkOption {
    type = lib.types.ints.positive;
    default = 5;
    description = "How many system generations to keep.";
  };

  config =
    if options ? launchd then
      {
        launchd.daemons.nix-gc = {
          script = ''
            set -eu
            ${nixBin}/nix-env -p /nix/var/nix/profiles/system \
              --delete-generations +${limit}
            exec ${nixBin}/nix-collect-garbage
          '';
          serviceConfig = {
            LowPriorityIO = true;
            Nice = 5;
            StartCalendarInterval = [
              {
                Hour = 3;
                Minute = 15;
              }
            ];
          };
        };
      }
    else
      {
        boot.loader.systemd-boot.configurationLimit = config.my.generationLimit;

        nix.gc = {
          automatic = true;
          dates = "daily";
        };

        systemd.services.nix-gc.serviceConfig.ExecStartPre = ''
          ${config.nix.package}/bin/nix-env -p /nix/var/nix/profiles/system \
            --delete-generations +${limit}
        '';
      };
}
