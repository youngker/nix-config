{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.dev.java;
in
{
  options.modules.dev.java = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };

    languageServer.enable = mkOption {
      type = types.bool;
      default = true;
      description = "Whether to install jdt-language-server, which brings its own JDK.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = [ pkgs.jdk ] ++ optional cfg.languageServer.enable pkgs.jdt-language-server;
  };
}
