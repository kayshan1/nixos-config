{ ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = false; # Prevents systemd portal conflicts with Home Manager
  };
}
