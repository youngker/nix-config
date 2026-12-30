{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.desktop.gtk;
in
{
  options.modules.desktop.gtk = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };
  };

  config = mkIf cfg.enable {
    home.packages = with pkgs; [
      dconf
      evince
      flameshot
      gedit
      meld
    ];
    gtk = {
      enable = true;
      font.name = "Lucida Grande";
      theme = {
        name = "Nordic";
        package = pkgs.nordic;
      };
    };
    # Sets the GTK cursor and XCURSOR_THEME/XCURSOR_SIZE for the compositor.
    # Adwaita has images up to 96px, which HiDPI outputs need.
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
      size = 36;
    };
  };
}
