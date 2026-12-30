{ lib, pkgs, ... }:

let
  chromiumHeadlessShell = pkgs.playwright-driver.browsers.override {
    withChromium = false;
    withChromiumHeadlessShell = true;
    withFfmpeg = false;
    withFirefox = false;
    withWebkit = false;
  };

  # On Darwin nixpkgs' mermaid-cli doesn't wrap mmdc with a browser, so point
  # Puppeteer at Playwright's headless Chromium shell from the Nix store.
  mermaidCli =
    if pkgs.stdenv.hostPlatform.isDarwin then
      pkgs.runCommand "mermaid-cli-wrapped"
        {
          nativeBuildInputs = [ pkgs.makeWrapper ];
        }
        ''
          shell=("${chromiumHeadlessShell}"/chromium_headless_shell-*/chrome-headless-shell-*/chrome-headless-shell)
          test "''${#shell[@]}" -eq 1
          test -x "''${shell[0]}"
          mkdir -p "$out/bin"
          makeWrapper ${lib.getExe pkgs.mermaid-cli} "$out/bin/mmdc" \
            --set-default PUPPETEER_EXECUTABLE_PATH "''${shell[0]}"
        ''
    else
      pkgs.mermaid-cli;
in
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
    mermaidCli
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
