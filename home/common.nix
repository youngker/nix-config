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
      git.enable = true;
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
