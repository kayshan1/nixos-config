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

  # Fastfetch
  programs.fastfetch = {
    enable = true;
  };
}
