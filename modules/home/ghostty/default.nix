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

  config = mkIf cfg.enable (
    let
      ghosttyBase = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

      ghosttyPkg =
        if pkgs.stdenv.hostPlatform.isLinux then
          pkgs.symlinkJoin {
            name = "ghostty-fcitx";
            paths = [ ghosttyBase ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/ghostty --set GTK_IM_MODULE kime
            '';
            inherit (ghosttyBase) meta;
          }
        else
          ghosttyBase;
    in
    {
      programs.ghostty = {
        enable = true;
        package = ghosttyPkg;
        enableZshIntegration = true;
        settings = {
          macos-option-as-alt = mkIf isDarwin true;
          # Font
          font-family = [
            "Fira Code"
            "Noto Sans CJK KR"
          ];
          font-family-italic = "__ghostty_missing_italic__";
          font-family-bold-italic = "__ghostty_missing_bold_italic__";
          font-synthetic-style = true;
          # font-family-italic = "";
          # font-family-bold-italic = "";
          # font-synthetic-style = true;
          font-size = 12;
          #        font-thicken = true;

          # Window
          window-padding-x = 10;
          window-padding-y = 8;
          window-decoration = false;
          window-width = 120;
          window-height = 35;

          # Appearance
          # theme = "Catppuccin Mocha";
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
            "ctrl+shift+tab=previous_tab"
            "ctrl+equal=increase_font_size:1"
            "ctrl+minus=decrease_font_size:1"
            "ctrl+0=reset_font_size"
            "ctrl+m=text:\\x0D"
            "ctrl+i=text:\\x09"
            "ctrl+[=text:\\x1B"
            "ctrl+tab=text:\\x1b[27;5;9~"
          ]
          ++ lib.optionals isDarwin [
            "ctrl+slash=text:\\x1f"
            "ctrl+space=text:\\x00"
          ];

          background = "#2E3440";
          foreground = "#D8DEE9";
          palette = [
            "0=#3B4252"
            "1=#BF616A"
            "2=#A3BE8C"
            "3=#EBCB8B"
            "4=#81A1C1"
            "5=#B48EAD"
            "6=#88C0D0"
            "7=#8FBCBB"
            "8=#4C566A"
            "9=#D08770"
            "10=#A3BE8C"
            "11=#EBCB8B"
            "12=#81A1C1"
            "13=#B48EAD"
            "14=#8FBCBB"
            "15=#ECEFF4"
          ];
        };
      };
    }
  );
}
