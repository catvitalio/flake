{
  description = "NixOS and macOS configuration flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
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
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nix-darwin,
      home-manager,
      agenix,
      disko,
      jovian,
      chaotic,
      lanzaboote,
      steam-config-nix,
      shoehorn,
      secrets,
      ...
    }:
    let
      inherit (nixpkgs) lib;
      system = "x86_64-linux";
      mkDarwin = import ./lib/mk-darwin.nix { inherit nix-darwin home-manager nixpkgs-unstable; };
      mkNixOS = import ./lib/mk-nixos.nix {
        inherit
          self
          secrets
          agenix
          disko
          nixpkgs
          nixpkgs-unstable
          system
          ;
      };
    in
    {
      packages = lib.genAttrs [ system "aarch64-darwin" ] (packageSystem: {
        unifideck = nixpkgs-unstable.legacyPackages.${packageSystem}.callPackage ./pkgs/unifideck.nix { };
        yandex-station = nixpkgs.legacyPackages.${packageSystem}.callPackage ./pkgs/yandex-station.nix { };
      });

      darwinConfigurations = lib.mapAttrs mkDarwin {
        macbook = { };
      };

      nixosConfigurations = lib.mapAttrs mkNixOS {
        homelab = { };
        steam = {
          unstable = true;
          modules = [
            jovian.nixosModules.default
            chaotic.nixosModules.default
            lanzaboote.nixosModules.lanzaboote
            steam-config-nix.nixosModules.default
          ];
          specialArgs = {
            inherit shoehorn;
          };
        };
      };
    };
}
