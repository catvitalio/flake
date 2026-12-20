{
  imports = [
    ../modules/user.nix
    ../dots/nvim.nix
    ../dots/zsh.nix
  ];

  nixpkgs.config.allowUnfree = true;
}
