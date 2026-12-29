{
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.modules.services.timesyncd;
in
{
  options.modules.services.timesyncd = {
    enable = mkEnableOption "systemd-timesyncd";

    timeZone = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "Asia/Seoul";
      description = "Value for `time.timeZone`. Left untouched when null.";
    };
  };

  config = mkIf cfg.enable {
    time.timeZone = mkIf (cfg.timeZone != null) cfg.timeZone;
    services.timesyncd.enable = true;
  };
}
