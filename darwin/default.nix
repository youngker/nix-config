{
  inputs,
  outputs,
  pkgs,
  lib,
  ...
}:

{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = {
      inherit inputs outputs;
    };
    users.${outputs.lib.user.name} = outputs.lib.homeConfigurations.darwin;
  };

  nix =
    let
      flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
    in
    {
      enable = false;
      channel.enable = false;
      # registry = lib.mapAttrs (_: flake: { inherit flake; }) flakeInputs;
      nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
      package = pkgs.nixVersions.stable;
      settings = {
        extra-experimental-features = [
          "nix-command"
          "flakes"
        ];
        trusted-users = [
          "root"
          "${outputs.lib.user.name}"
        ];
      };
    };

  users.users.${outputs.lib.user.name} = {
    home = "/Users/${outputs.lib.user.name}";
    shell = pkgs.zsh;
  };

  programs.zsh.enable = true;

  modules = {
    services = {
      yabai.enable = true;
      skhd.enable = true;
    };
  };

  environment.systemPath = [ "/run/current-system/sw/bin" ];

  documentation.enable = false;

  system = {
    primaryUser = "${outputs.lib.user.name}";

    defaults = {
      NSGlobalDomain = {
        KeyRepeat = 1;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        _HIHideMenuBar = true;
      };

      dock = {
        autohide = true;
        orientation = "right";
        showhidden = true;
        tilesize = 40;
      };

      finder = {
        QuitMenuItem = false;
      };

      trackpad = {
        Clicking = true;
        TrackpadThreeFingerDrag = true;
      };
    };

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };

    activationScripts.postActivation.text = "sudo chsh -s ${pkgs.zsh}/bin/zsh";
    stateVersion = 4;
  };
}
