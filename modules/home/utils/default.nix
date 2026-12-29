{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.base.utils;
  # Prefer the unstable channel when the flake provides it, otherwise use pkgs.
  channel = pkgs.unstable or pkgs;
in
{
  options.modules.base.utils = {
    enable = mkEnableOption "common command line utilities";

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Additional packages installed on top of the built-in utilities.";
    };
  };

  config = mkIf cfg.enable {
    home.packages =
      with pkgs;
      [
        ast-grep
        bat
        cachix
        # clj-opengrok
        curl
        dust
        eza
        fd
        feh
        file
        findutils
        fontconfig
        fzf
        gawk
        global
        gnugrep
        gnumake
        gnupg
        gnuplot
        gnused
        gnutar
        graphviz
        htop
        hub
        jq
        killall
        less
        lsof
        m4
        mdbook
        more
        ncftp
        # ncurses
        new-codesearch
        nixfmt
        nixpkgs-fmt
        p7zip
        parallel
        patch
        patchutils
        plantuml
        procs
        pstree
        ripgrep
        stow
        termshark
        tio
        tree
        universal-ctags
        unrar
        unzip
        usbutils
        net-tools
        wget
        xclip
        zoekt
        channel.tgrep
      ]
      ++ pkgs.lib.optionals (!pkgs.stdenv.hostPlatform.isAarch64) [
        spotify
      ]
      ++ cfg.extraPackages;
  };
}
