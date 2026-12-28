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

## home-manager only (asahi)
``` shell
$ make asahi/build
$ make asahi/switch
```

## etc
``` shell
$ make update   # nix flake update
$ make check    # nix flake check
$ make format   # nix fmt
$ make clean    # garbage collect
```
