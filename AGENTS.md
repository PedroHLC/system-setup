# Repository instructions

- Gate host-specific Home Manager features in the host’s `specs.nix`.
  Default and expose the flag in `home-configurations/pedrohlc/utils/default.nix`.
  Keep the feature in the shared Home Manager profile under `home-configurations/pedrohlc/`.
- Put shared host addresses and service ports in `common/ssot.nix`.
  Reference that inventory from clients and servers.
- Put VPS service configuration in `nixos-configurations/vps-lab/servers/`
  and import it from `nixos-configurations/vps-lab/default.nix`.
- When adding stateful software to `desktop` or `xbox`, check which paths
  must survive the ZFS rollback and declare persistence for them.
