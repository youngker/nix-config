{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.services.xserver;
in
{
  options.modules.services.xserver = {
    enable = mkEnableOption "X server";

    xrdp.enable = mkEnableOption "remote desktop access through xrdp (opens TCP port 3389)";
  };

  config = mkIf cfg.enable {
    services.xserver = {
      enable = true;
      desktopManager.xterm.enable = true;
      xkb.layout = "us";
      dpi = 179;
      upscaleDefaultCursor = true;
      serverFlagsSection = ''
        Option "BlankTime" "5"
        Option "StandbyTime" "5"
        Option "SuspendTime" "5"
        Option "OffTime" "5"
      '';
    };
    services.xrdp = mkIf cfg.xrdp.enable {
      enable = true;
      openFirewall = true;
    };
    services.displayManager.sddm.enable = true;
  };
}
