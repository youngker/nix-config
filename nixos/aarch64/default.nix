{
  inputs,
  outputs,
  pkgs,
  lib,
  ...
}:

{
  imports = [
    inputs.hardware.nixosModules.common-hidpi
    ../common
    ./hardware-configuration.nix
  ];

  home-manager.users.${outputs.lib.user.name} = outputs.lib.homeConfigurations.nixos-aarch64;

  # Clipboard and display size of the host, clean shutdown from it.
  services.spice-vdagentd.enable = true;
  services.qemuGuest.enable = true;

  # Runs programs made for other distributions. The eca server that Emacs
  # downloads is only linked statically for x86_64.
  programs.nix-ld.enable = true;

  modules = {
    # The host decides when to sleep.
    boot.systemd.suspendWhenIdle = false;

    hardware = {
      pulseaudio.enable = false;
    };

    services = {
      docker.enable = true;
      ewm.enable = true;
      jack.enable = false;
      virtualbox.enable = false;
      wayland.enable = true;
      xserver.enable = false;
    };
  };
}
