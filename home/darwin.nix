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
    sessionVariables = {
      FONTCONFIG_FILE = "${pkgs.makeFontsConf {
        fontDirectories = [
          "/System/Library/Fonts"
          "/Library/Fonts"
          pkgs.noto-cjk
        ];
      }}";
    };
  };

  modules = {
    services = {
      emacs.enable = true;
    };

    desktop = {
      font.enable = true;
    };

    darwin = {
      amethyst.enable = true;
      darwin-settings.enable = true;
      firefox.enable = true;
      rectangle.enable = true;
    };
  };
}
