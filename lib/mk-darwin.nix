{
  nix-darwin,
  home-manager,
  nixpkgs-unstable,
}:
name:
{
  modules ? [ ],
}:
nix-darwin.lib.darwinSystem {
  specialArgs.pkgsUnstable = nixpkgs-unstable.legacyPackages.aarch64-darwin;
  modules = [
    home-manager.darwinModules.home-manager
    # Determinate Nix manages the daemon and its configuration.
    { nix.enable = false; }
  ]
  ++ modules
  ++ [ ../hosts/${name} ];
}
