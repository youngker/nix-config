{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  inherit (lib) optionals optionalAttrs;
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  cfg = config.modules.apps.ghostty;
in
{
  options.modules.apps.ghostty = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };
  };

  config = mkIf cfg.enable {
    programs.ghostty = {
      enable = true;

      enableZshIntegration = true;

      settings = {
        # Font
        font-family = "JetBrainsMono Nerd Font";
        font-size = 12;
        font-thicken = true;

        # Window
        window-padding-x = 10;
        window-padding-y = 8;
        window-decoration = false;
        window-width = 120;
        window-height = 35;

        # Appearance
        theme = "Catppuccin Mocha";
        background-opacity = 0.95;
        background-blur = 20;

        # Cursor
        cursor-style = "block";
        cursor-style-blink = false;

        # Terminal
        shell-integration = "zsh";
        shell-integration-features = "cursor,sudo,title";

        # Behavior
        confirm-close-surface = false;
        copy-on-select = false;
        mouse-hide-while-typing = true;

        # Scrollback
        scrollback-limit = 10000;

        # Clipboard
        clipboard-read = "allow";
        clipboard-write = "allow";

        # Keybindings
        keybind = [
          "ctrl+shift+enter=new_split:down"
          "ctrl+shift+backslash=new_split:right"
          "ctrl+shift+w=close_surface"
          "ctrl+shift+left=goto_split:left"
          "ctrl+shift+right=goto_split:right"
          "ctrl+shift+up=goto_split:up"
          "ctrl+shift+down=goto_split:down"
          "ctrl+shift+t=new_tab"
          "ctrl+tab=next_tab"
          "ctrl+shift+tab=previous_tab"
        ];
      };
    };
  };
}
