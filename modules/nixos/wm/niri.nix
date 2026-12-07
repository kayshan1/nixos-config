{ pkgs, ... }:

{
  programs.niri.enable = true;
  environment.systemPackages = [ pkgs.xwayland-satellite ]; # Required for X11 apps/games in Niri
}
