{ lib, ... }:

{
  options.my.user = lib.mkOption {
    type = lib.types.str;
    default = "v";
    description = "The interactive user this host is set up for.";
  };
}
