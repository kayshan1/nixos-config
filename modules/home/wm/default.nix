{ lib, wm, ... }:

{
  imports =
    lib.optional (wm == "hyprland") ./hyprland.nix
    ++ lib.optional (wm == "niri") ./niri.nix;
}
