{ lib, ... }:

with lib;
let
  mkColor =
    default: description:
    mkOption {
      type = types.strMatching "#[0-9a-fA-F]{6}";
      inherit default description;
    };

  mkAnsiColors =
    variant: colors: mapAttrs (name: default: mkColor default "ANSI ${variant} ${name}.") colors;
in
{
  # Shared colors (Nord by default). This module only holds values;
  # other modules read them through `config.modules.theme`.
  options.modules.theme = {
    background = mkColor "#2E3440" "Background color.";
    foreground = mkColor "#D8DEE9" "Foreground color.";
    selection = mkColor "#434C5E" "Background color of focused or selected UI elements.";

    normal = mkAnsiColors "normal" {
      black = "#3B4252";
      red = "#BF616A";
      green = "#A3BE8C";
      yellow = "#EBCB8B";
      blue = "#81A1C1";
      magenta = "#B48EAD";
      cyan = "#88C0D0";
      white = "#8FBCBB";
    };

    bright = mkAnsiColors "bright" {
      black = "#4C566A";
      red = "#D08770";
      green = "#A3BE8C";
      yellow = "#EBCB8B";
      blue = "#81A1C1";
      magenta = "#B48EAD";
      cyan = "#8FBCBB";
      white = "#ECEFF4";
    };
  };
}
