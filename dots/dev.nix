{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    cmake
    gcc
    tree-sitter

    # Snacks, including lazygit's pager and image previews.
    delta
    fd
    imagemagick
    lazygit
    ripgrep

    # Diagrams.
    graphviz
    mermaid-cli
    plantuml

    # Language servers, formatters and linters.
    cargo
    clippy
    eslint
    go
    golangci-lint
    gopls
    gotools
    libxml2.bin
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
    vscode-langservers-extracted
    vtsls
  ];
}
