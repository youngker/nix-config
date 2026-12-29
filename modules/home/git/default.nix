{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.dev.git;
  git = getExe cfg.package;

  defaultAliases = {
    amend = "commit --amend -C HEAD";
    authors =
      ''!"${git} log --pretty=format:%aN''
      + " | ${pkgs.coreutils}/bin/sort"
      + " | ${pkgs.coreutils}/bin/uniq -c"
      + " | ${pkgs.coreutils}/bin/sort -rn\"";
    b = "branch --color -v";
    ca = "commit --amend";
    changes = "diff --name-status -r";
    clone = "clone --recursive";
    co = "checkout";
    cp = "cherry-pick";
    dc = "diff --cached";
    dh = "diff HEAD";
    ds = "diff --staged";
    from = "!${git} bisect start && ${git} bisect bad HEAD && ${git} bisect good";
    ls-ignored = "ls-files --exclude-standard --ignored --others";
    rc = "rebase --continue";
    rh = "reset --hard";
    ri = "rebase --interactive";
    rs = "rebase --skip";
    ru = "remote update --prune";
    snap = "!${git} stash && ${git} stash apply";
    snaplog = "!${git} log refs/snapshots/refs/heads/$(${git} rev-parse HEAD)";
    spull = "!${git} stash && ${git} pull && ${git} stash pop";
    su = "submodule update --init --recursive";
    undo = "reset --soft HEAD^";
    w = "status -sb";
    wdiff = "diff --color-words";
    l =
      "log --graph --pretty=format:'%Cred%h%Creset"
      + " —%Cblue%d%Creset %s %Cgreen(%cr)%Creset'"
      + " --abbrev-commit --date=relative --show-notes=*";
  };
in
{
  options.modules.dev.git = {
    enable = mkEnableOption "git";

    package = mkPackageOption pkgs "git" { };

    userName = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "Jane Doe";
      description = "Value for `user.name`. Not set when null.";
    };

    userEmail = mkOption {
      type = types.nullOr types.str;
      default = null;
      example = "jane@example.com";
      description = "Value for `user.email`. Not set when null.";
    };

    extraAliases = mkOption {
      type = types.attrsOf types.str;
      default = { };
      example = {
        st = "status";
      };
      description = "Extra git aliases, merged over the built-in ones.";
    };

    extraPackages = mkOption {
      type = types.listOf types.package;
      default = [ ];
      example = literalExpression "[ pkgs.git-repo ]";
      description = "Additional git-related packages to install.";
    };
  };

  config = mkIf cfg.enable {
    home.packages = cfg.extraPackages;
    programs.git = {
      enable = true;
      package = cfg.package;
      settings = {
        user = filterAttrs (_: v: v != null) {
          name = cfg.userName;
          email = cfg.userEmail;
        };
        alias = defaultAliases // cfg.extraAliases;
      };
    };
  };
}
