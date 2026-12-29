{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.desktop.font;
  allPackages = cfg.packages ++ cfg.extraPackages;
in
{
  options.modules.desktop.font = {
    enable = mkEnableOption "desktop fonts";

    packages = mkOption {
      type = types.listOf types.package;
      default = with pkgs; [
        d2coding
        fira-code
        font-awesome
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        sarasa-gothic
      ];
      defaultText = literalExpression "[ pkgs.d2coding pkgs.fira-code ... ]";
      description = "Base set of font packages to install. Override to replace the defaults.";
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression "[ pkgs.jetbrains-mono ]";
      description = "Additional font packages installed on top of `packages`.";
    };

    systemDirectories = mkOption {
      type = types.listOf types.str;
      default = optionals pkgs.stdenv.hostPlatform.isDarwin [
        "/System/Library/Fonts"
        "/Library/Fonts"
      ];
      defaultText = literalExpression ''[ "/System/Library/Fonts" "/Library/Fonts" ] on Darwin, [ ] otherwise'';
      description = ''
        System font directories added to the generated fontconfig file.
        Only used on Darwin, where `FONTCONFIG_FILE` is set explicitly.
      '';
    };
  };

  config = mkIf cfg.enable {
    fonts.fontconfig.enable = true;

    home.packages = allPackages;

    home.sessionVariables = mkIf pkgs.stdenv.hostPlatform.isDarwin {
      FONTCONFIG_FILE = "${pkgs.makeFontsConf {
        fontDirectories = cfg.systemDirectories ++ allPackages;
      }}";
    };
  };
}
