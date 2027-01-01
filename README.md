# youngker's nix-config

## Clone
git clone https://github.com/youngker/nix-config

## install nix (macos, linux, wsl)
``` shell
$ make setup
```

## edit user.nix
``` nix
{
  host = "nixos";
  name = "youngker";
  full = "YoungJoo Lee";
  email = "youngker@gmail.com";
  timezone = "Asia/Seoul";
}
```

## build (nixos, wsl, macos)
``` shell
$ make build
```

## switch (nixos, wsl, macos)
``` shell
$ make switch
```

## home-manager only (non-NixOS linux)
``` shell
$ make linux/build
$ make linux/switch
```

## install the aarch64 VM (UTM)
1. Create a VM (UTM: Virtualize, Linux) and boot the NixOS ARM64 ISO.
2. In the VM, set a temporary password with `sudo passwd` and look up the
   address with `ip a`.
3. On the host:
``` shell
$ make vm/install NIXADDR=<VM IP address>
```
This erases the disk of the VM and installs `nixos-aarch64`.

## install on real hardware
Boot the machine from a USB drive with the NixOS ISO for its architecture, with
UEFI and without Secure Boot. Set a password and look up the address as above,
then run on another computer:
``` shell
$ make pc/install NIXADDR=<IP address>                   # nixos-x86_64
$ make pc/install NIXADDR=<IP address> HOST=nixos-<name> # nixos/<name>
```
This erases a whole disk, dual boot is not supported. It detects the hardware and
offers to save the new `hardware-configuration.nix` in this repository.

## etc
``` shell
$ make update   # nix flake update
$ make check    # nix flake check
$ make format   # nix fmt
$ make clean    # garbage collect
$ make size     # largest packages, N=50 for more lines
```
