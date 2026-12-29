{
  config,
  lib,
  ...
}:

with lib;
let
  inherit (config.modules) shell;
  cfg = config.modules.apps.zsh;
in
{
  imports = [ ../shell ];

  options.modules.apps.zsh = {
    enable = mkEnableOption "zsh";
  };

  config = mkIf cfg.enable {
    programs.zsh = {
      enable = true;
      enableCompletion = false;
      autosuggestion.enable = true;

      initContent = ''
        function set_win_title(){
          echo -ne "\033]0; $HOST: $PWD \007"
        }
        precmd_functions+=(set_win_title)

        ${shell.initExtra}
      '';

      envExtra = "set -o emacs";

      history = {
        size = 50000;
        save = 500000;
        path = "${config.xdg.configHome}/zsh/history";
        ignoreDups = true;
        share = true;
        extended = true;
      };

      inherit (shell) sessionVariables;
      shellAliases = shell.aliases;
    };
  };
}
