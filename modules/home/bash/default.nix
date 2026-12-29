{
  config,
  lib,
  ...
}:

with lib;
let
  inherit (config.modules) shell;
  cfg = config.modules.apps.bash;
in
{
  imports = [ ../shell ];

  options.modules.apps.bash = {
    enable = mkEnableOption "bash";
  };

  # The starship prompt is initialized by programs.starship when it is enabled.
  config = mkIf cfg.enable {
    programs.bash = {
      enable = true;
      enableCompletion = false;
      inherit (shell) initExtra sessionVariables;
      shellAliases = shell.aliases;
    };
  };
}
