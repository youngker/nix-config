{
  inputs,
  lib,
  outputs,
  pkgs,
  ...
}:

{
  imports = [ ./common.nix ];

  home = {
    homeDirectory = "/Users/${outputs.lib.user.name}";
  };

  modules = {
    services = {
      emacs.enable = true;
    };

    dev = {
      haskell.enable = lib.mkForce false;
      ocaml.enable = lib.mkForce false;
    };

    desktop = {
      font = {
        enable = true;
        extraPackages = [ pkgs.noto-cjk ];
      };
    };

    darwin = {
      amethyst.enable = true;
      darwin-settings.enable = true;
      firefox.enable = true;
      rectangle.enable = true;
      utm.enable = true;
    };
  };
}
