{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  emacs = config.programs.emacs.enable;
  emacsclient = "${config.programs.emacs.finalPackage}/bin/emacsclient";
  vi = "${pkgs.vim}/bin/vi";
  git = "${pkgs.git}/bin/git";
in
{
  # Environment and aliases shared by the bash and zsh modules. This module only
  # holds values; the built-in ones are defaults, so hosts can add or override
  # individual entries.
  options.modules.shell = {
    sessionVariables = mkOption {
      type = types.attrsOf types.str;
      default = { };
      example = {
        BROWSER = "chromium";
      };
      description = "Environment variables set in both bash and zsh.";
    };

    aliases = mkOption {
      type = types.attrsOf types.str;
      default = { };
      example = {
        ll = "ls -l";
      };
      description = "Aliases defined in both bash and zsh.";
    };

    initExtra = mkOption {
      type = types.lines;
      default = "";
      description = "Code run by interactive bash and zsh shells; must work in both.";
    };
  };

  config.modules.shell = {
    # `my` is this repository, see nix.registry in home/.
    initExtra = ''
      mkproj() {
        if [ "$#" -ne 2 ] || [ -z "$1" ] || [ -z "$2" ]; then
          echo "usage: mkproj <cpp|rust|android|agl|org> <directory>" >&2
          return 1
        fi
        if [ -e "$2" ]; then
          echo "mkproj: $2 already exists" >&2
          return 1
        fi
        # --refresh: do not reuse a cached, possibly outdated template
        nix flake new --refresh -t "my#$1" "$2" && cd "$2" && ${git} init && ${git} add .
      }
    '';

    sessionVariables = mapAttrs (_: mkDefault) {
      PATH = "$HOME/.nix-profile/bin:$PATH";
      BROWSER = "firefox";
      EDITOR = if emacs then "${emacsclient} -tc" else vi;
      ALTERNATE_EDITOR = vi;
      LANG = "en_US.UTF-8";
      LC_CTYPE = "en_US.UTF-8";
      LEDGER_COLOR = "true";
      LESS = "-FRSXM";
      LESSCHARSET = "utf-8";
      PAGER = "less";
      PROMPT = "%m %~ $ ";
      PROMPT_DIRTRIM = "2";
      QT_QPA_PLATFORMTHEME = "qt5ct";
      RPROMPT = "";
      TERMINFO_DIRS = "${config.home.profileDirectory}/share/terminfo";
      TINC_USE_NIX = "yes";
      WORDCHARS = "";
    };

    aliases = mapAttrs (_: mkDefault) (
      {
        b = "${git} b";
        bad = "${git} bisect bad";
        cat = "${pkgs.bat}/bin/bat";
        good = "${git} bisect good";
        l = "${git} l";
        ls = "${pkgs.eza}/bin/eza --sort=Name";
        par = "${pkgs.parallel}/bin/parallel";
        rX = "${pkgs.coreutils}/bin/chmod -R ugo+rX";
        w = "${git} w";
      }
      // optionalAttrs emacs {
        e = "${emacsclient} -tca 'emacs -nw'";
        eg = "${emacsclient} -nce '(select-frame-set-input-focus (selected-frame))' > /dev/null";
        ek = "${emacsclient} -e '(kill-emacs)'";
      }
    );
  };
}
