{
  description = "NixOS and macOS configuration flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    nvim-config = {
      url = "github:catvitalio/nvim-config";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    agenix.url = "github:ryantm/agenix";
    disko.url = "github:nix-community/disko";

    jovian = {
      url = "github:Jovian-Experiments/Jovian-NixOS";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    secrets = {
      url = "git+ssh://git@github.com/catvitalio/secrets.git";
      flake = false;
    };

    chaotic.url = "github:chaotic-cx/nyx/nyxpkgs-unstable";

    steam-config-nix = {
      url = "github:different-name/steam-config-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    shoehorn = {
      url = "github:catvitalio/shoehorn";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs =
    inputs:
    let
      inherit (inputs) nixpkgs nixpkgs-unstable;
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      mkHost = import ./lib/mk-host.nix { inherit inputs system; };
    in
    {
      packages.${system} = {
        unifideck = nixpkgs-unstable.legacyPackages.${system}.callPackage ./pkgs/unifideck.nix { };
        yandex-station = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/yandex-station.nix { };
      };

      darwinConfigurations = lib.mapAttrs mkHost.darwin {
        macbook = { };
      };

      nixosConfigurations = lib.mapAttrs mkHost.nixos {
        homelab = { };
        steam = {
          unstable = true;
          modules = [
            inputs.jovian.nixosModules.default
            inputs.chaotic.nixosModules.default
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.steam-config-nix.nixosModules.default
          ];
          specialArgs = {
            inherit (inputs) shoehorn;
          };
        };
      };
    };
}
