# The top lambda and it super set of parameters.
{ config, pkgs, lib, ssot, ... }: with ssot;

# NixOS-defined options
{
  # Network.
  networking = {
    hostId = "7116ddca";
    hostName = machines.desktop.hostname;

    # Wireguard Client
    wireguard.interfaces.wg0 = {
      ips = [ "${machines.desktop.vpn.v4}/${vpn.mask.v4}" "${machines.desktop.vpn.v6}/${vpn.mask.v6}" ];
      privateKeyFile = "/var/persistent/secrets/wireguard-keys/private";
    };

    wireguard.interfaces.wg1.privateKeyFile = "/var/persistent/secrets/wgcf-teams/private";
  };

  # UPS monitoring
  power.ups = {
    enable = false;
    ups.sms-gamer = {
      driver = "sms_ser";
      description = "sms-gamer";
      port = "/dev/ttyUSB0";
    };

    users.first = {
      passwordFile = "/var/persistent/secrets/ups.psw";
      upsmon = "primary";
    };

    upsmon.monitor.sms-gamer = {
      user = "first";
    };
  };

  # B550I AORUS PRO AX issue with suspension
  systemd.services.fix-b550i-acpi-wakeup = {
    description = "Disable misbehaving device from waking-up computer from sleep.";
    wantedBy = [ "multi-user.target" ];
    serviceConfig.Type = "oneshot";
    script = ''
      echo GPP0 > /proc/acpi/wakeup
    '';
  };

  # Gaming mouse stuff
  services.ratbagd.enable = true;

  # Limit resources used by nix-daemon.
  systemd.services.nix-daemon.serviceConfig.AllowedCPUs = "2-23";

  # Extra packages
  environment.systemPackages = with pkgs; [
    (cfwarp-add.override { substitutions = { "192.168.0.1" = "192.168.98.1"; }; })
    i2pd
    nixos-next-shot
    qbittorrent-nox
    uxplay
    virtiofsd # for libvirtd

    # Gaming
    heroic
    openrct2
    recomplauncher
  ];

  # Airplay right speaker and network
  services.shairport-sync.settings = {
    general.interface = "eno1";
    pipewire.sink_target = "alsa_output.pci-0000_09_00.1.hdmi-stereo-extra3";
  };

  # One-button virtualization for some tests of mine
  virtualisation.libvirtd = {
    enable = true;
    onBoot = "ignore";
    onShutdown = "shutdown";
  };
  users.extraUsers.pedrohlc.extraGroups = [ "libvirtd" ];

  # Not important but persistent files
  environment.persistence = {
    "/var/persistent" = {
      users.pedrohlc.directories = [
        ".config/OpenRCT2"
        ".local/share/diasurgical"
        ".local/share/vcmi"
      ];
    };
    "/var/residues" = {
      users.pedrohlc.directories = [
        ".cache/vcmi"
        ".config/vcmi"
        ".config/VCMI Team"
      ];
      directories = [
        "/var/lib/nut"
        "/var/lib/libvirt"
      ];
    };
  };

  services.punktfunk.host = {
    enable = true;
    users = [ "pedrohlc" ];
    gamescopeHdr = true;
    desktopSession = false; # Should be off for a gamescope box.
    gamestream = true;
    autoStart = true;
    environmentFile = "/var/persistent/secrets/punktfunk-host.env";
  };

  # Allows streaming with KMS
  security.wrappers.sunshine = {
    source = "${pkgs.sunshine}/bin/sunshine";
    capabilities = "cap_sys_admin+pie";
    owner = "root";
    group = "root";
  };

  # This machine has some power-grid issue that sometimes turn on the PC without powering the second M.2 slot,
  # in this case it's better to shut it down.
  services.emergencyShutdown.enable = true;
  specialisation.safe.configuration.services.emergencyShutdown.enable = lib.mkForce false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?
  home-manager.users.pedrohlc.home.stateVersion = "23.11"; # Did you read the comment?
}
