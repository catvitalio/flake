{
  config,
  pkgs,
  ...
}:

let
  user = config.my.user;
  authorizedKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBf43Z9OMTqpOs2ncg0TUmEJmHN24HERiAirRSWInFpW catvitalio@gmail.com";
in
{
  imports = [ ./users.nix ];
  environment.systemPackages = [ pkgs.bat ];

  users.users = {
    ${user} = {
      isNormalUser = true;
      description = user;
      extraGroups = [
        "networkmanager"
        "wheel"
        "video"
        "audio"
        "users"
        "input"
      ];
      shell = pkgs.zsh;
      hashedPasswordFile = config.age.secrets.vPass.path;
      openssh.authorizedKeys.keys = [
        authorizedKey
      ];
    };
    root = {
      shell = pkgs.zsh;
      openssh.authorizedKeys.keys = [
        authorizedKey
      ];
    };
  };

  nix.settings.trusted-users = [
    user
    "root"
  ];
}
