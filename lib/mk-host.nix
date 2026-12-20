{ inputs, system }:
let
  hostModules = platform: name: [
    ../hosts
    ../hosts/${platform}
    ../hosts/${platform}/${name}
  ];
in
{
  darwin =
    name:
    {
      modules ? [ ],
    }:
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs.pkgsUnstable = inputs.nixpkgs-unstable.legacyPackages.aarch64-darwin;
      modules = [
        inputs.home-manager.darwinModules.home-manager
      ]
      ++ modules
      ++ hostModules "darwin" name;
    };

  nixos =
    name:
    {
      unstable ? false,
      modules ? [ ],
      specialArgs ? { },
    }:
    let
      nixpkgs = if unstable then inputs.nixpkgs-unstable else inputs.nixpkgs;
    in
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit (inputs) secrets;
        agenix-cli = inputs.agenix.packages.${system}.default;
        devices = import ../inventory/devices.nix;
        network = import ../inventory/network.nix;
      }
      // specialArgs;
      modules = [
        inputs.agenix.nixosModules.default
        inputs.disko.nixosModules.disko
        { networking.hostName = name; }
      ]
      ++ modules
      ++ hostModules "nixos" name;
    };
}
