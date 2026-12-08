{
  config,
  lib,
  pkgs,
  ...
}:
let
  syncthingBatteryGuard = pkgs.writeShellApplication {
    name = "syncthing-battery-guard";
    runtimeInputs = [
      config.systemd.package
      pkgs.glib
    ];
    text = builtins.readFile ./battery-guard.sh;
  };
in
{
  config = lib.mkIf config.services.tlp.enable {
    services.upower.enable = true;

    systemd.user.services.syncthing-battery-guard = {
      description = "Stop Syncthing on battery power and resume on AC";
      after = [ "syncthing.service" ];
      wantedBy = [ "default.target" ];
      unitConfig.ConditionPathExists = "%h/.config/systemd/user/syncthing.service";
      serviceConfig = {
        ExecStart = "${syncthingBatteryGuard}/bin/syncthing-battery-guard";
        Restart = "always";
        RestartSec = "5s";
      };
    };
  };
}
