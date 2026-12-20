{
  lib,
  options,
  pkgs,
  ...
}:

let
  # nix-darwin has no system Neovim module.
  hasNeovimModule = options.programs ? neovim;
in
{
  programs = lib.optionalAttrs hasNeovimModule {
    neovim = {
      enable = true;
      defaultEditor = true;
      vimAlias = true;
    };
  };

  environment.variables.EDITOR = "nvim";
  environment.systemPackages =
    with pkgs;
    [
      nixfmt
      nixd
      neovim-remote
      ripgrep
      gcc
      lazygit
      cmake
    ]
    ++ lib.optional (!hasNeovimModule) neovim;
}
