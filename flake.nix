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
    home-manager-unstable = {
      url = "github:nix-community/home-manager";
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
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nix-darwin,
      home-manager,
      home-manager-unstable,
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
      system = "x86_64-linux";
      mkHost = import ./lib/mk-host.nix {
        inherit
          self
          secrets
          agenix
          system
          ;
      };
    in
    {
      packages = nixpkgs.lib.genAttrs [ system "aarch64-darwin" ] (packageSystem: {
        unifideck = nixpkgs-unstable.legacyPackages.${packageSystem}.callPackage ./pkgs/unifideck.nix { };
        yandex-station = nixpkgs.legacyPackages.${packageSystem}.callPackage ./pkgs/yandex-station.nix { };
      });

      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        specialArgs.pkgsUnstable = nixpkgs-unstable.legacyPackages.aarch64-darwin;
        modules = [
          home-manager.darwinModules.home-manager
          ./hosts/macbook
        ];
      };

      nixosConfigurations = {
        homelab = mkHost nixpkgs {
          modules = [
            home-manager.nixosModules.home-manager
            disko.nixosModules.disko
            ./modules/reverse-proxy.nix
            ./modules/nightly-build.nix
            ./modules/sidestore-reflector.nix
            ./hosts/homelab
          ];
        };

        steam = mkHost nixpkgs-unstable {
          modules = [
            home-manager-unstable.nixosModules.home-manager
            disko.nixosModules.disko
            jovian.nixosModules.default
            chaotic.nixosModules.default
            lanzaboote.nixosModules.lanzaboote
            steam-config-nix.nixosModules.default
            ./modules/nightly-build.nix
            ./hosts/steam
          ];
          specialArgs = {
            inherit shoehorn;
          };
        };
      };
    };
}
