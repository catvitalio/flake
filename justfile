deploy host:
    nix run nixpkgs#nixos-rebuild -- \
        switch \
        --flake .#{{host}} \
        --target-host root@{{host}} \
        --build-host root@{{host}}

deploy-homelab: (deploy "homelab")
deploy-steam: (deploy "steam")

build-steam:
    ssh root@homelab 'systemctl start nightly-build-steam.service && readlink /var/lib/nightly-build/steam/result'

update input="":
    nix flake update {{input}}

update-secrets: (update "secrets")

clean host:
    ssh root@{{host}} 'nix-collect-garbage -d'

update-unifideck:
    nix run github:Mic92/nix-update/v1.17.0 -- --flake unifideck --version-regex 'Release-(.*)'

update-yandex-station:
    nix run github:Mic92/nix-update/v1.17.0 -- \
        --flake yandex-station \
        --version-regex 'v(.*)' \
        --override-filename pkgs/yandex-station.nix
