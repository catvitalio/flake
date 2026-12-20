deploy-nixos host:
    #!/usr/bin/env bash
    set -eu
    host={{quote(host)}}
    drv=$(nix eval --raw ".#nixosConfigurations.$host.config.system.build.toplevel.drvPath")
    nix-copy-closure --to "root@$host" "$drv"
    ssh "root@$host" systemd-run --collect --wait --quiet --pipe \
        /run/current-system/sw/bin/bash -s -- "$drv" < modules/nightly-build/switch.sh

deploy-darwin host:
    sudo darwin-rebuild switch --flake .#{{quote(host)}}

deploy-homelab: (deploy-nixos "homelab")
deploy-steam: (deploy-nixos "steam")
deploy-macbook: (deploy-darwin "macbook")

check:
    nixfmt --check flake.nix
    find dots hosts inventory lib modules pkgs -name '*.nix' -type f -exec nixfmt --check {} +
    bash -n modules/nightly-build/switch.sh
    nix eval --no-update-lock-file --json .#nixosConfigurations --apply 'builtins.mapAttrs (_: host: host.config.system.build.toplevel.drvPath)'
    nix flake check --no-build --all-systems --no-update-lock-file
    nix eval --json .#darwinConfigurations --apply 'builtins.mapAttrs (_: host: host.system.drvPath)'
    nix eval --json .#packages --apply 'builtins.mapAttrs (_: builtins.mapAttrs (_: pkg: pkg.drvPath))'

build-steam:
    ssh root@homelab 'systemctl start nightly-build-steam.service && readlink /var/lib/nightly-build/steam/result'

update input="":
    nix flake update {{input}}

update-secrets: (update "secrets")

clean host:
    ssh root@{{host}} 'nix-collect-garbage -d'

update-unifideck:
    nix run github:Mic92/nix-update/v1.17.0 -- \
        --flake packages.x86_64-linux.unifideck \
        --version-regex 'Release-(.*)' \
        --override-filename pkgs/unifideck.nix

update-yandex-station:
    nix run github:Mic92/nix-update/v1.17.0 -- \
        --flake packages.x86_64-linux.yandex-station \
        --version-regex 'v(.*)' \
        --override-filename pkgs/yandex-station.nix
