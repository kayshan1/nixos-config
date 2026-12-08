{ ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = true;
    settings = {
      "$mod" = "SUPER";
      monitor = [ ",preferred,auto,1" ];

      # Launch Noctalia Shell on startup
      exec-once = [ "noctalia" ];

      env = [
        "LIBVA_DRIVER_NAME,nvidia"
        "__GLX_VENDOR_LIBRARY_NAME,nvidia"
      ];

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        layout = "dwindle";
      };

      decoration = {
        rounding = 10;
        blur.enabled = false; # Saves VRAM on RTX 3060 Ti 8GB
      };

      misc = {
        vrr = 1; # Enables adaptive sync / G-Sync in fullscreen games
      };

      render = {
        direct_scanout = true; # Bypasses compositor overhead for fullscreen games
      };

      # Matching keybinds across all 3 WMs
      bind = [
        "$mod, Return, exec, kitty"
        "$mod, Space, exec, noctalia ipc call launcher toggle"
        "$mod, Z, exec, zeditor"
        "$mod, E, exec, luciole"
        "$mod, A, exec, code"
        "$mod, W, exec, noctalia ipc call wallpaper toggle"
        "$mod, S, exec, noctalia ipc call controlCenter toggle"
        "$mod, ESCAPE, exec, noctalia ipc call sessionMenu lock"
        "$mod, Q, killactive"
        "$mod, F, fullscreen"
        "$mod SHIFT, F, togglefloating"

        # Focus & Workspaces
        "$mod, H, movefocus, l"
        "$mod, J, movefocus, d"
        "$mod, K, movefocus, u"
        "$mod, L, movefocus, r"
        "$mod, 1, workspace, 1"
        "$mod, 2, workspace, 2"
        "$mod, 3, workspace, 3"
        "$mod, 4, workspace, 4"
        "$mod, 5, workspace, 5"
        "$mod SHIFT, 1, movetoworkspace, 1"
        "$mod SHIFT, 2, movetoworkspace, 2"
        "$mod SHIFT, 3, movetoworkspace, 3"
        "$mod SHIFT, 4, movetoworkspace, 4"
        "$mod SHIFT, 5, movetoworkspace, 5"
      ];

      bindm = [
        "$mod, mouse:272, movewindow"
        "$mod, mouse:273, resizewindow"
      ];
    };

    # Source Noctalia's dynamic Material 3 wallpaper colors and apply to window borders
    extraConfig = ''
      source = ~/.config/hypr/noctalia.conf

      general {
        col.active_border = $primary $tertiary 45deg
        col.inactive_border = $outline_variant
      }
    '';
  };
}
