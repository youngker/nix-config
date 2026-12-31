{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.services.emacs;
in
{
  options.modules.services.emacs = {
    enable = mkOption {
      type = types.bool;
      default = false;
    };
  };

  config = mkIf cfg.enable {
    services.emacs = {
      enable = true;
      # Start once the session is known, see the condition below.
      startWithUserSession = mkIf pkgs.stdenv.hostPlatform.isLinux "graphical";
    };
    # EWM is an Emacs server already, a second daemon would only sit idle.
    systemd.user.services.emacs = mkIf pkgs.stdenv.hostPlatform.isLinux {
      Unit.ConditionEnvironment = "!XDG_CURRENT_DESKTOP=ewm";
    };
    launchd.agents.emacs.config.EnvironmentVariables = mkIf pkgs.stdenv.hostPlatform.isDarwin {
      TERMINFO_DIRS = "${pkgs.ghostty-bin}/Applications/Ghostty.app/Contents/Resources/terminfo:/usr/share/terminfo";
    };
  };
}
