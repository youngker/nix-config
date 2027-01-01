# Shared by the Linux desktops, see x86_64.nix and aarch64.nix.
{
  outputs,
  ...
}:

{
  imports = [ ./common.nix ];

  home = {
    homeDirectory = "/home/${outputs.lib.user.name}";
  };

  modules = {
    apps = {
      qemu.enable = true;
      vim.enable = true;
      webbrowser.enable = true;
      zathura.enable = true;
    };

    desktop = {
      font.enable = true;
      gtk.enable = true;
      hyprland.enable = false;
      niri.enable = true;
      qt.enable = true;
      rofi.enable = true;
      waybar.enable = true;
    };

    dev = {
      gdb.enable = true;
      guile.enable = true;
    };

    services = {
      dunst.enable = true;
      emacs.enable = true;
      mpd.enable = false;
    };

    i18n.inputMethod = {
      kime.enable = true;
    };
  };
}
