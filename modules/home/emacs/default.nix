{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.dev.emacs;

  # Clone the Emacs configuration only when ~/.emacs.d does not exist yet.
  # Clone into a temporary directory first so a failure never leaves a partial one.
  cloneConfig = pkgs.writeShellScript "clone-emacs-config" ''
    target="$HOME/.emacs.d"
    attempts="$1"
    if [ -e "$target" ] || [ -L "$target" ]; then
      exit 0
    fi

    tmp="$(${pkgs.coreutils}/bin/mktemp -d "$HOME/.emacs.d.clone.XXXXXX")" || exit 1
    trap '${pkgs.coreutils}/bin/rm -rf "$tmp"' EXIT

    for i in $(${pkgs.coreutils}/bin/seq "$attempts"); do
      if GIT_TERMINAL_PROMPT=0 ${pkgs.git}/bin/git clone --recurse-submodules \
        ${escapeShellArg cfg.configRepo} "$tmp/repo"; then
        ${pkgs.coreutils}/bin/mv -T "$tmp/repo" "$target"
        exit
      fi
      ${pkgs.coreutils}/bin/rm -rf "$tmp/repo"
      [ "$i" -eq "$attempts" ] || ${pkgs.coreutils}/bin/sleep 5
    done
    echo "could not clone ${cfg.configRepo}" >&2
    exit 1
  '';
in
{
  options.modules.dev.emacs = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };

    configRepo = mkOption {
      type = types.nullOr types.str;
      default = "https://github.com/youngker/emacs.d.git";
      description = "Repository cloned to ~/.emacs.d when it does not exist; null disables it.";
    };
  };

  config = mkIf cfg.enable (mkMerge [
    {
      programs.emacs = {
        enable = true;
        #      package = pkgs.emacs-unstable-pgtk;
        package = pkgs.emacs-pgtk;
        extraPackages = import ./emacs-extra-package.nix pkgs;
      };
    }

    # On NixOS, activation can run before the network is up, so use a user
    # service that retries and finishes before the Emacs daemon starts.
    (mkIf (cfg.configRepo != null && pkgs.stdenv.hostPlatform.isLinux) {
      systemd.user.services.emacs-config = {
        Unit = {
          Description = "Clone the Emacs configuration";
          Before = [ "emacs.service" ];
          ConditionPathExists = "!%h/.emacs.d";
        };
        Service = {
          Type = "oneshot";
          ExecStart = "${cloneConfig} 12";
        };
        Install.WantedBy = [ "default.target" ];
      };
    })

    (mkIf (cfg.configRepo != null && pkgs.stdenv.hostPlatform.isDarwin) {
      home.activation.cloneEmacsConfig =
        hm.dag.entryBetween [ "setupLaunchAgents" ] [ "writeBoundary" ]
          ''
            run ${cloneConfig} 1 || warnEcho "Emacs configuration was not cloned"
          '';
    })
  ]);
}
