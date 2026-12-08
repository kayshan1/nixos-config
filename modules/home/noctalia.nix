{ inputs, pkgs, lib, wm, ... }:

{
  imports = [
    inputs.noctalia.homeModules.default
    inputs.luciole.homeModules.default
  ];

  programs.noctalia = {
    enable = true;
    settings = {
      theme = {
        mode = "dark";
        shell_mode = "follow";
        source = "wallpaper"; # Automatically generates palette from active wallpaper
        wallpaper_scheme = "m3-fruit-salad";  # OR m3-content
        sync_color_scheme = true; # Syncs dark/light preference to browsers & portals
        templates = {
          enable_builtin_templates = true;
          enable_community_templates = true;
          # Automatically theme GTK3, GTK4, Kitty, Zed, and Fastfetch
          builtin_ids = [
            "gtk3"
            "gtk4"
            "kitty"
            "zed"
            "neovim"
          ] ++ lib.optional (wm == "hyprland") "hyprland"
            ++ lib.optional (wm == "niri") "niri";
          community_ids = [
            "fastfetch"
          ];
        };
      };
    };
  };

  programs.luciole = {
    enable = true;
    settings.browser.view_mode = "grid";
  };

  # Ensure GTK3 uses adw-gtk3 so Noctalia's generated CSS colors apply cleanly
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
  };
}
