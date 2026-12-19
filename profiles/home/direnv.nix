{ config, ... }:

{
  home-manager.users.${config.my.user}.programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    config.global.load_dotenv = true;
    nix-direnv.enable = true;
  };
}
