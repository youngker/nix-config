{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.boot.systemd;
in
{
  options.modules.boot.systemd = {
    enable = mkEnableOption "systemd-boot and logind settings";

    suspendWhenIdle = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to suspend after 10 minutes without activity.";
    };
  };

  config = mkIf cfg.enable {
    boot.loader.systemd-boot.enable = true;
    systemd.services.NetworkManager-wait-online.enable = false;
    services.logind.settings = mkIf cfg.suspendWhenIdle {
      Login = {
        IdleAction = "suspend";
        IdleActionSec = "10min";
      };
    };
  };
}
