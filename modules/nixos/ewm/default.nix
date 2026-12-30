{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.services.ewm;
in
{
  imports = [ inputs.ewm.nixosModules.default ];

  options.modules.services.ewm = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };
  };

  config = mkIf cfg.enable {
    programs.ewm = {
      enable = true;
      # EWM runs its own Emacs, so give it the same packages as home-manager's.
      emacsPackage = pkgs.emacs-pgtk.pkgs.withPackages (
        epkgs:
        (import ../../home/emacs/emacs-extra-package.nix pkgs epkgs) ++ [ config.programs.ewm.package ]
      );
    };

    # Emacs can segfault in GTK's key repeat timer while EWM shuts down. The unit
    # has Restart=on-failure, so C-x C-c would restart EWM instead of logging out.
    # M-x ewm-restart exits with 15 and still restarts.
    systemd.user.services.ewm.serviceConfig.RestartPreventExitStatus = "SIGSEGV";
  };
}
