{
  inputs,
  outputs,
  pkgs,
  lib,
  isWsl ? false,
  ...
}:

{
  imports = [
    inputs.nixos-wsl.nixosModules.wsl
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-pc-ssd
    ../common
    ./hardware-configuration.nix
  ];

  home-manager.users.${outputs.lib.user.name} = outputs.lib.homeConfigurations.nixos-wsl;

  wsl = {
    enable = true;
    defaultUser = outputs.lib.user.name;
    startMenuLaunchers = true;
  };

  modules = {
    hardware = {
      pulseaudio.enable = false;
    };
    services = {
      docker.enable = false;
      jack.enable = false;
      virtualbox.enable = false;
      wayland.enable = false;
      xserver.enable = false;
    };
  };
}
