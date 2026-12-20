# Run on the target. Manual deployments send a derivation, Steam sends a
# prebuilt system. Build outside the lock and pin the result while waiting.
set -eu
export PATH=/run/current-system/sw/bin
work=$(mktemp -d)
trap 'rm -r "$work"' EXIT
nix-store --realise "$1" --add-root "$work/system" >/dev/null
system=$(readlink -f "$work/system")

# Both callers already run this script in a transient unit. Keep the profile
# change and activation in that unit, under a single target-wide lock.
export NIXOS_REBUILD_NO_SYSTEMD_RUN=1
flock --close /run/nixos-deploy.lock nixos-rebuild switch --store-path "$system"
