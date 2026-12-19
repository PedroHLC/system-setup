{ ssot, flakes, mkNixOS, ... }:

mkNixOS {
  system = "x86_64-linux";
  specs = ./specs.nix;
  extraModules = [
    flakes.impermanence.nixosModules.impermanence
    flakes.punktfunk.nixosModules.default
    ../../nixos-modules/4k-nohidpi.nix
    ../../nixos-modules/amdcpu.nix
    ../../nixos-modules/airplay-speaker.nix
    ../../nixos-modules/ctrl-near-space-key.nix
    ../../nixos-modules/emergency-shutdown.nix
    ../../nixos-modules/focusrite-hifi.nix
    ../../nixos-modules/journal-upload.nix
    ../../nixos-modules/jovian.nix
    ../../nixos-modules/ksysrqd.nix
    ../../nixos-modules/local-ai.nix
    ../../nixos-modules/monitor-follow-usb.nix
    ../../nixos-modules/pw-hifi.nix
    ../../nixos-modules/seat.nix
    ../../nixos-modules/tv-display.nix
    ../../nixos-modules/wgcf-teams.nix
    ../../nixos-modules/wireguard-client.nix
    ./configuration.nix
    ./hardware-configuration.nix
  ];
  extraConfig = {
    permittedInsecurePackages = [
      "keybase-gui-6.6.3"
    ];
  };
  extraOverlays = [
    (import ../../overlays/seat.nix)
    (import "${flakes.jovian}/overlay.nix")
  ];
}
