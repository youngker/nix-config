{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  inherit (config.modules) theme;
  cfg = config.modules.apps.ghostty;

  # ANSI order: indexes 0-7 are normal, 8-15 are bright.
  ansiNames = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "magenta"
    "cyan"
    "white"
  ];
in
{
  imports = [ ../theme ];

  options.modules.apps.ghostty = {
    enable = mkEnableOption "ghostty terminal";

    font = {
      family = mkOption {
        type = types.listOf types.str;
        default = [ "D2Coding" ];
        example = [
          "Fira Code"
          "Noto Sans CJK KR"
        ];
        description = "Font families in fallback order.";
      };

      size = mkOption {
        type = types.number;
        default = 14;
        description = "Font size in points.";
      };
    };

    theme = {
      background = mkOption {
        type = types.str;
        default = theme.background;
        defaultText = literalExpression "config.modules.theme.background";
        description = "Background color.";
      };

      foreground = mkOption {
        type = types.str;
        default = theme.foreground;
        defaultText = literalExpression "config.modules.theme.foreground";
        description = "Foreground color.";
      };

      palette = mkOption {
        type = types.listOf types.str;
        default = imap0 (i: color: "${toString i}=${color}") (
          map (name: theme.normal.${name}) ansiNames ++ map (name: theme.bright.${name}) ansiNames
        );
        defaultText = literalMD "the 16 colors from `config.modules.theme`";
        description = "ANSI palette entries in ghostty's `N=#RRGGBB` format.";
      };
    };

    opacity = mkOption {
      type = types.float;
      default = 0.95;
      description = "Background opacity.";
    };

    gtkImModule = mkOption {
      type = types.nullOr types.str;
      default =
        let
          im = config.i18n.inputMethod;
        in
        if im.enable && im.type != null then
          {
            fcitx5 = "fcitx";
            kime = "kime";
            ibus = "ibus";
          }
          .${im.type} or null
        else
          null;
      defaultText = literalMD "derived from `config.i18n.inputMethod`";
      example = "fcitx";
      description = ''
        `GTK_IM_MODULE` value ghostty is started with on Linux.
        The variable is left untouched when null.
      '';
    };

    softwareRendering = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to draw on the CPU on Linux. For virtual machines whose GPU
        acceleration lacks what ghostty needs, OpenGL 4.3. Programs started in the
        terminal still use the GPU.
      '';
    };

    extraKeybinds = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "ctrl+shift+n=new_window" ];
      description = "Additional keybindings appended to the built-in ones.";
    };

    extraSettings = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      example = {
        scrollback-limit = 50000;
      };
      description = ''
        Additional ghostty settings. Keys defined here replace the built-in
        values with the same name (top level, not a deep merge).
      '';
    };
  };

  config = mkIf cfg.enable (
    let
      ghosttyBase = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

      ghosttyPkg =
        if pkgs.stdenv.hostPlatform.isLinux && (cfg.gtkImModule != null || cfg.softwareRendering) then
          pkgs.symlinkJoin {
            name = "ghostty-fcitx";
            paths = [ ghosttyBase ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild =
              optionalString (cfg.gtkImModule != null) ''
                # EWM serves input methods itself and needs the variable unset.
                wrapProgram $out/bin/ghostty --run ${escapeShellArg ''[ "$XDG_CURRENT_DESKTOP" = ewm ] || export GTK_IM_MODULE=${escapeShellArg cfg.gtkImModule}''}
              ''
              + optionalString cfg.softwareRendering ''
                wrapProgram $out/bin/ghostty --set LIBGL_ALWAYS_SOFTWARE 1
                # The services start the original program by its full path.
                for service in $out/share/dbus-1/services/*.service $out/share/systemd/user/*.service; do
                  sed -i 's|${ghosttyBase}/bin/ghostty|'"$out"'/bin/ghostty|' "$service"
                done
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
          env = mkIf cfg.softwareRendering "LIBGL_ALWAYS_SOFTWARE=0";
          # Font
          font-family = cfg.font.family;
          font-synthetic-style = true;
          font-size = cfg.font.size;
          font-thicken = true;

          # Window
          window-padding-x = 10;
          window-padding-y = 8;
          window-decoration = false;

          # Appearance
          background-opacity = cfg.opacity;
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
            "ctrl+m=text:\\x0D"
            "ctrl+i=text:\\x09"
            "ctrl+[=text:\\x1B"
            "ctrl+tab=text:\\x1b[27;5;9~"
            "ctrl+alt+enter=unbind"
            "ctrl+enter=text:\\x0D"
            "ctrl+equal=increase_font_size:1"
            "ctrl+minus=decrease_font_size:1"
            "ctrl+0=reset_font_size"
          ]
          ++ lib.optionals isDarwin [
            "ctrl+slash=text:\\x1f"
            "ctrl+space=text:\\x00"
          ]
          ++ cfg.extraKeybinds;

          background = cfg.theme.background;
          foreground = cfg.theme.foreground;
          palette = cfg.theme.palette;
        }
        // cfg.extraSettings;
      };
    }
  );
}
