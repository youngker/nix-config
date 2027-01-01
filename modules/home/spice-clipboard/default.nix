{
  config,
  lib,
  pkgs,
  ...
}:

with lib;
let
  cfg = config.modules.services.spice-clipboard;

  # spice-vdagent only knows the X11 clipboard. Xwayland passes it on to Wayland
  # only while an X11 window has the focus, so copy the text over in both
  # directions. Nothing is written when both sides are equal, this ends the loop.
  bridge = pkgs.writeShellApplication {
    name = "spice-clipboard-bridge";
    runtimeInputs = with pkgs; [
      clipnotify
      coreutils
      diffutils
      wl-clipboard
      xclip
    ];
    text = ''
      dir=$(mktemp -d "$XDG_RUNTIME_DIR/spice-clipboard.XXXXXX")
      trap 'rm -rf "$dir"' EXIT

      x11_text() { timeout 5 xclip -o -selection clipboard -t UTF8_STRING 2>/dev/null; }
      wayland_text() { timeout 5 wl-paste --no-newline --type text 2>/dev/null; }

      # Runs for every change of the Wayland clipboard, with the text as input.
      if [ "''${1:-}" = to-x11 ]; then
        cat >"$dir/new"
        x11_text >"$dir/old" || true
        if [ -s "$dir/new" ] && ! cmp -s "$dir/new" "$dir/old"; then
          xclip -i -selection clipboard <"$dir/new" >/dev/null 2>&1
        fi
        exit
      fi

      wl-paste --no-newline --type text --watch "$0" to-x11 &
      watcher=$!

      while kill -0 "$watcher" && clipnotify -s clipboard; do
        x11_text >"$dir/new" || continue
        wayland_text >"$dir/old" || true
        if [ -s "$dir/new" ] && ! cmp -s "$dir/new" "$dir/old"; then
          wl-copy --type text/plain <"$dir/new"
        fi
      done
      # Let systemd start it again.
      exit 1
    '';
  };

  service = description: command: {
    Unit = {
      Description = description;
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
      # Not on real hardware.
      ConditionPathExists = "/dev/virtio-ports/com.redhat.spice.0";
    };
    Service = {
      ExecStart = command;
      Environment = [
        "DISPLAY=${cfg.display}"
        "GDK_BACKEND=x11"
      ];
      Restart = "on-failure";
      RestartSec = 3;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
in
{
  options.modules.services.spice-clipboard = {
    enable = mkEnableOption ''
      sharing text in the clipboard with the host of a SPICE virtual machine.
      Needs `services.spice-vdagentd` in NixOS and Xwayland'';

    display = mkOption {
      type = types.str;
      default = ":0";
      description = "X11 display of Xwayland.";
    };
  };

  config = mkIf cfg.enable {
    systemd.user.services = {
      spice-vdagent = service "SPICE guest agent" "${pkgs.spice-vdagent}/bin/spice-vdagent -x";
      spice-clipboard-bridge = service "X11 and Wayland clipboard bridge" (getExe bridge);
    };
  };
}
