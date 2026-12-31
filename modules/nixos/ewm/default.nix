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

  # pwayl hands its dmabuf to the compositor after a glFlush and without a fence.
  # NVIDIA has no implicit sync, so the compositor can read the buffer before it
  # is drawn and show old text. Wait for the drawing instead.
  emacs-pwayl = pkgs.emacs31-pwayl.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace src/pwaylskia.c --replace-fail "glFlush ();" "glFinish ();"
    '';
  });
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
      # pwayl is the GTK-free build that renders on the GPU.
      emacsPackage = emacs-pwayl.pkgs.withPackages (
        epkgs:
        (import ../../home/emacs/emacs-extra-package.nix pkgs epkgs) ++ [ config.programs.ewm.package ]
      );
    };

    # SDDM remembers the last session by its store path, which changes on rebuilds,
    # and then falls back to this one.
    services.displayManager.defaultSession = "ewm";

    # Emacs can segfault in GTK's key repeat timer while EWM shuts down. The unit
    # has Restart=on-failure, so C-x C-c would restart EWM instead of logging out.
    # M-x ewm-restart exits with 15 and still restarts.
    systemd.user.services.ewm.serviceConfig = {
      RestartPreventExitStatus = "SIGSEGV";
      # EWM relays Emacs input methods over text-input-v3, which applications only
      # use without an IM module. Other sessions keep the one from home-manager.
      UnsetEnvironment = [
        "GTK_IM_MODULE"
        "QT_IM_MODULE"
        "XMODIFIERS"
      ];
    };
  };
}
