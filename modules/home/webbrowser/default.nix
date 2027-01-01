{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.apps.webbrowser;
in
{
  options.modules.apps.webbrowser = {
    enable = mkEnableOption "web browsers";

    packages = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        brave
        firefox
      ];
      defaultText = literalExpression "[ pkgs.brave pkgs.firefox ]";
      description = "Browsers to install.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = cfg.packages;
  };
}
