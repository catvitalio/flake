{ config, ... }:

{
  home-manager.users.${config.my.user}.programs.mise = {
    enable = true;
    globalConfig.settings.python.uv_venv_auto = "source";
  };
}
