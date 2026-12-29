{
  inputs,
  outputs,
  pkgs,
  ...
}:

{
  home = {
    homeDirectory = "/home/${outputs.lib.user.name}";
    username = "${outputs.lib.user.name}";
    stateVersion = "26.11";
  };

  # Allows e.g. `nix flake new -t my#rust my-app`.
  nix.registry.my.to = {
    type = "github";
    owner = "youngker";
    repo = "nix-config";
  };

  modules = {
    apps = {
      vim.enable = true;
      bash.enable = true;
      starship.enable = true;
      zsh.enable = true;
      xterm-24bit.enable = true;
    };

    base = {
      core.enable = true;
      utils.enable = true;
    };

    dev = {
      emacs.enable = true;
      git = {
        enable = true;
        userName = outputs.lib.user.full;
        userEmail = outputs.lib.user.email;
        extraPackages = [ pkgs.git-repo ];
      };
    };
  };
}
