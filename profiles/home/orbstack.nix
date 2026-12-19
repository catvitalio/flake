{ config, lib, ... }:

{
  home-manager.users.${config.my.user}.programs.zsh.initContent = lib.mkOrder 505 ''
    [[ -r ~/.orbstack/shell/init.zsh ]] && source ~/.orbstack/shell/init.zsh
  '';
}
