{
  inputs,
  outputs,
  pkgs,
  ...
}:

{
  home = {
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
      alacritty.enable = true;
      ghostty.enable = true;
      bash.enable = true;
      bingwallpaper.enable = true;
      fzf.enable = true;
      pandoc.enable = true;
      starship.enable = true;
      xterm-24bit.enable = true;
      zsh.enable = true;
    };

    base = {
      core.enable = true;
      utils.enable = true;
    };

    dev = {
      ai.enable = true;
      clojure.enable = true;
      cmake.enable = true;
      cpp.enable = true;
      emacs.enable = true;
      erlang.enable = true;
      git = {
        enable = true;
        userName = outputs.lib.user.full;
        userEmail = outputs.lib.user.email;
        extraPackages = [ pkgs.git-repo ];
      };
      go.enable = true;
      haskell.enable = true;
      java.enable = true;
      nix.enable = true;
      ocaml.enable = true;
      python.enable = true;
      rust.enable = true;
      texlive.enable = false;
    };
  };
}
