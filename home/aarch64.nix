{ lib, pkgs, ... }:

{
  imports = [ ./linux.nix ];

  modules = {
    apps = {
      # The virtual GPU of UTM only offers OpenGL 2.1.
      alacritty = {
        font.family = "D2Coding";
        softwareRendering = true;
      };
      ghostty.softwareRendering = true;

      # Too large for the VM, like the rest below. mkForce overrides the shared
      # files imported above.
      qemu.enable = lib.mkForce false;
      webbrowser.packages = [ pkgs.firefox ];
    };

    dev = {
      haskell.enable = lib.mkForce false;
      ocaml.enable = lib.mkForce false;
      java.languageServer.enable = false;
    };

    graphic = {
      apps.enable = false;
    };

    services = {
      spice-clipboard.enable = true;
    };
  };
}
