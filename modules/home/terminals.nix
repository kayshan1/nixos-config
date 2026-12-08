{ pkgs, ... }:

{
  # Kitty Terminal: Include Noctalia's dynamically generated color file
  programs.kitty = {
    enable = true;
    font = {
      name = "Maple Mono NF";
      size = 11;
    };
    settings = {
      window_padding_width = 10;
      confirm_os_window_close = 0;
    };
    extraConfig = ''
      # Dynamically updated by Noctalia when wallpaper changes
      include ~/.config/kitty/noctalia.conf
    '';
  };

  # Per-app keyd rules: Send Ctrl+Shift+C/V inside Kitty instead of Ctrl+C/V
  xdg.configFile."keyd/app.conf".text = ''
    [kitty]
    meta.c = C-S-c
    meta.v = C-S-v
  '';

  # Run keyd-application-mapper in the Wayland session for per-window class detection
  systemd.user.services.keyd-application-mapper = {
    Unit = {
      Description = "keyd per-application key remapping daemon";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.keyd}/bin/keyd-application-mapper";
      Restart = "on-failure";
      RestartSec = 2;
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
