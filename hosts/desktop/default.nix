{ inputs, username, hostname, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/core.nix
    ../../modules/nixos/nvidia.nix
    ../../modules/nixos/desktop.nix
    ../../modules/nixos/packages.nix
    ../../modules/nixos/flatpak.nix
    ../../modules/nixos/dev-services.nix
    #./../../modules/nixos/docker.nix
    #./../../modules/nixos/git.nix
  ];

  networking.hostName = hostname;
  system.stateVersion = "26.11"; # Keep whatever version your initial install generated
}
