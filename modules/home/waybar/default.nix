{
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.modules.desktop.waybar;

  # ./config is written for hyprland. On niri, unnamed workspaces only have a
  # {value}, and their numbers restart on every output, so each bar shows just
  # the workspaces of its own output.
  adaptConfig =
    {
      hyprland = id;
      niri =
        replaceStrings
          [
            "hyprland/"
            "{name}{icon}"
            ''"all-outputs": true''
          ]
          [
            "niri/"
            "{value}{icon}"
            ''"all-outputs": false''
          ];
    }
    .${cfg.compositor};
in
{
  options.modules.desktop.waybar = {
    enable = mkEnableOption "waybar";

    compositor = mkOption {
      type = types.enum [
        "hyprland"
        "niri"
      ];
      default = if config.modules.desktop.niri.enable or false then "niri" else "hyprland";
      defaultText = literalMD "`niri` when `modules.desktop.niri` is enabled, otherwise `hyprland`";
      description = "Compositor whose workspace and window modules are shown.";
    };
  };

  config = mkIf cfg.enable {
    programs.waybar = {
      enable = true;
      style = builtins.readFile ./style.css;
    };
    xdg.configFile."waybar/config".text = adaptConfig (builtins.readFile ./config);
  };
}
