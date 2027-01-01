{
  imports = [ ./linux.nix ];

  modules = {
    apps = {
      android.enable = true;
      vscode.enable = true;
    };

    audio = {
      apps.enable = true;
      jack.enable = true;
    };

    dev = {
      sbcl.enable = true;
    };

    graphic = {
      apps.enable = true;
    };
  };
}
