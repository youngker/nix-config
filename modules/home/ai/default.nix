{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.dev.ai;
  # Prefer the unstable channel when the flake provides it, otherwise use pkgs.
  channel = pkgs.unstable or pkgs;
in
{
  options.modules.dev.ai = {
    enable = mkEnableOption "AI tooling";

    packages = mkOption {
      type = types.listOf types.package;
      default = with channel; [
        antigravity-cli
        claude-agent-acp
        claude-code
        ollama
      ];
      defaultText = literalExpression "[ pkgs.unstable.claude-code ... ]  # falls back to pkgs";
      description = "AI tool packages to install.";
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      description = "Additional AI tool packages installed on top of `packages`.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = cfg.packages ++ cfg.extraPackages;
  };
}
