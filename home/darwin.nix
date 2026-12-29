{
  inputs,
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
    };
  };
}
