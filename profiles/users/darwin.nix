{ config, ... }:

let
  user = config.my.user;
in
{
  imports = [ ./common.nix ];

  system.primaryUser = user;
  users.knownUsers = [ "root" ];
  users.users = {
    ${user}.home = "/Users/${user}";

    root = {
      uid = 0;
      gid = 0;
      shell = "/bin/zsh";
    };
  };
}
