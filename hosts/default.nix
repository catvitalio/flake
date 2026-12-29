{
  imports = [
    ../modules/generations.nix
    ../modules/user.nix
    ../dots/zsh.nix
  ];

  nixpkgs.config.allowUnfree = true;
}
