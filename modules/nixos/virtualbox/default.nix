{
  config,
  lib,
  ...
}:

with lib;
let
  cfg = config.modules.services.virtualbox;
in
{
  options.modules.services.virtualbox = {
    enable = mkEnableOption "VirtualBox host";

    users = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "alice" ];
      description = "Users added to the `vboxusers` group.";
    };
  };

  config = mkIf cfg.enable {
    virtualisation = {
      virtualbox = {
        host.enable = true;
        host.enableExtensionPack = true;
      };
    };
    users.extraGroups.vboxusers.members = cfg.users;
  };
}
