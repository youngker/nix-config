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
  cfg = config.modules.apps.alacritty;
in
{
  imports = [ ../theme ];

  options.modules.apps.alacritty = {
    enable = mkEnableOption "alacritty terminal";

    font = {
      family = mkOption {
        type = types.str;
        default = "Monaco";
        example = "D2Coding";
        description = "Font family.";
      };

      size = mkOption {
        type = types.number;
        default = 11.0;
        description = "Font size in points.";
      };
    };

    opacity = mkOption {
      type = types.numbers.between 0 1;
      default = 0.98;
      description = "Window opacity.";
    };

    softwareRendering = mkOption {
      type = types.bool;
      default = false;
      description = ''
        Whether to draw on the CPU on Linux. For virtual machines whose GPU
        acceleration lacks what alacritty needs to show text. Programs started in the
        terminal inherit this, because alacritty applies its `env` setting to
        itself as well.
      '';
    };

    extraKeybinds = mkOption {
      type = types.listOf (types.attrsOf types.anything);
      default = [ ];
      example = [
        {
          key = "N";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
      ];
      description = "Additional keybindings appended to the built-in ones.";
    };

    extraSettings = mkOption {
      type = types.attrsOf types.anything;
      default = { };
      example = {
        scrolling.history = 50000;
      };
      description = ''
        Additional alacritty settings, deep-merged over the built-in ones.
        Lists are replaced, not concatenated.
      '';
    };
  };

  config = mkIf cfg.enable {
    programs.alacritty = {
      enable = true;
      package = mkIf cfg.softwareRendering (
        pkgs.symlinkJoin {
          name = "alacritty-software";
          paths = [ pkgs.alacritty ];
          nativeBuildInputs = [ pkgs.makeWrapper ];
          postBuild = "wrapProgram $out/bin/alacritty --set LIBGL_ALWAYS_SOFTWARE 1";
          inherit (pkgs.alacritty) meta version;
        }
      );
      settings = recursiveUpdate {
        env.TERM = "xterm-24bit";
        window = {
          padding = {
            x = 10;
            y = 10;
          };
          decorations = "none";
          startup_mode = "Windowed";
          opacity = cfg.opacity;
          option_as_alt = mkIf isDarwin "Both";
        };
        scrolling.history = 10000;
        font.normal = {
          family = cfg.font.family;
          style = "Regular";
        };
        font.size = cfg.font.size;
        colors = {
          primary = {
            inherit (theme) background foreground;
          };
          inherit (theme) normal bright;
        };
        selection = {
          semantic_escape_chars = '',│`|:"' ()[]{}<>	'';
          save_to_clipboard = true;
        };
        terminal.shell = {
          program = "${pkgs.zsh}/bin/zsh";
        };

        keyboard.bindings = [
          {
            key = "Equals";
            mods = "Control";
            action = "IncreaseFontSize";
          }
          {
            key = "Minus";
            mods = "Control";
            action = "DecreaseFontSize";
          }
          {
            key = "Key0";
            mods = "Control";
            action = "resetFontSize";
          }
          {
            key = "Tab";
            mods = "Control";
            chars = "\\u001b[27;5;9~";
          }
        ]
        ++ optionals isDarwin [
          {
            key = "Slash";
            mods = "Control";
            chars = "\\u001F";
          }
          {
            key = "Space";
            mods = "Control";
            chars = "\\u0000";
          }
        ]
        ++ cfg.extraKeybinds;
      } cfg.extraSettings;
    };
  };
}
