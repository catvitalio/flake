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
      cmake
      gcc
      tree-sitter

      # Snacks, including lazygit's pager and image previews.
      delta
      fd
      imagemagick
      lazygit
      ripgrep

      # Language servers, formatters and linters.
      cargo
      clippy
      codebook
      eslint
      go # gofmt
      golangci-lint
      gopls
      gotools # goimports
      libxml2.bin # xmllint
      lua-language-server
      nil
      nixd
      nixfmt
      prettier
      prettierd
      ruff
      rust-analyzer
      rustc
      rustfmt
      selene
      stylua
      swiftformat
      swiftlint
      taplo
      ty
      vscode-langservers-extracted # vscode-json-language-server
      vtsls
    ]
    ++ lib.optional (!hasNeovimModule) neovim;
}
