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
    #../../modules/nixos/nexzy-dev.nix
    #../../modules/nixos/docker.nix
    #../../modules/nixos/gaming.nix
  ];

  # Service needed fro nexzy-dev
  #services.nexzyDev.enable = true;

  networking.hostName = hostname;
  system.stateVersion = "26.11"; # Keep whatever version your initial install generated
}
