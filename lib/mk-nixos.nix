{
  self,
  secrets,
  agenix,
  disko,
  nixpkgs,
  nixpkgs-unstable,
  system,
}:

name:
{
  unstable ? false,
  modules ? [ ],
  specialArgs ? { },
}:
let
  nixpkgsInput = if unstable then nixpkgs-unstable else nixpkgs;
  agenix-cli = agenix.packages.${system}.default;
in
nixpkgsInput.lib.nixosSystem {
  inherit system;
  specialArgs = {
    inherit self secrets agenix-cli;
    devices = import ./devices.nix;
  }
  // specialArgs;
  modules = [
    agenix.nixosModules.default
    ({ pkgs, ... }: { _module.args.helpers = import ./helpers.nix pkgs; })
    disko.nixosModules.disko
    { networking.hostName = name; }
  ]
  ++ modules
  ++ [ ../hosts/${name} ];
}
