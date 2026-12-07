{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Media & Utilities
    mpv
    imv
    jq
    yq-go
    bat
    eza
    fzf
    zoxide
  ];
}
