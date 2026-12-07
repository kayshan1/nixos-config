{ config, lib, ... }:

{
  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = true;
      pictures = "${config.home.homeDirectory}/Pictures";
      download = "${config.home.homeDirectory}/Downloads";
      documents = "${config.home.homeDirectory}/Documents";
      videos = "${config.home.homeDirectory}/Videos";
    };
    mime.enable = true;
    mimeApps = {
      enable = true;
      defaultApplications = {
        # Web Browser (Helium)
        "x-scheme-handler/http" = [ "helium-browser.desktop" ];
        "x-scheme-handler/https" = [ "helium-browser.desktop" ];
        "text/html" = [ "helium-browser.desktop" ];

        # File Manager (Luciole)
        "inode/directory" = [ "dev.noctalia.luciole.desktop" ];

        # Text & Code (Zed)
        "text/plain" = [ "dev.zed.Zed.desktop" ];
        "application/json" = [ "dev.zed.Zed.desktop" ];

        # Media (mpv & imv)
        "video/mp4" = [ "mpv.desktop" ];
        "video/x-matroska" = [ "mpv.desktop" ];
        "video/webm" = [ "mpv.desktop" ];
        "image/png" = [ "imv.desktop" ];
        "image/jpeg" = [ "imv.desktop" ];
        "image/webp" = [ "imv.desktop" ];
      };
    };
  };

  # Qt Wayland Theme Support
  qt = {
    enable = true;
    platformTheme.name = lib.mkForce "qtct";
  };
}
