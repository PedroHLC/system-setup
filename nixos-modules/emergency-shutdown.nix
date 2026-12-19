{ config, lib, ... }:

let
  cfg = config.services.emergencyShutdown;
in
{
  options.services.emergencyShutdown = {
    enable = lib.mkEnableOption "power off instead of entering emergency mode";
  };

  config = lib.mkIf cfg.enable {
    systemd.targets.emergency = {
      requires = [ "poweroff.target" ];
      after = [ "poweroff.target" ];
      conflicts = [
        "rescue.target"
        "multi-user.target"
        "graphical.target"
      ];
      unitConfig = {
        DefaultDependencies = "no";
        JobTimeoutSec = "30s";
        JobTimeoutAction = "poweroff";
      };
    };
  };
}
