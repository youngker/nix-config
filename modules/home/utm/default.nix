{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.darwin.utm;
  # Prefer the unstable channel when the flake provides it, otherwise use pkgs.
  channel = pkgs.unstable or pkgs;
in
{
  options.modules.darwin.utm = {
    enable = mkEnableOption "UTM virtual machines";
  };

  config = mkIf cfg.enable { home.packages = [ channel.utm ]; };
}
