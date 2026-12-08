{ inputs, pkgs, username, ... }:

{
  imports = [
    inputs.helium.nixosModules.default
  ];

  nixpkgs.overlays = [
    inputs.helium.overlays.default
  ];

  # Nix Helper (Clean build logs, package diffs, and automatic flake path)
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 7d --keep 5";
    };
    flake = "/home/${username}/nixos-config";
  };

  # Helium Browser with Wayland flags
  programs.helium = {
    enable = true;
    flags = [
      "--ozone-platform-hint=auto"
      "--enable-features=WaylandWindowDecorations"
    ];
  };

  # System-wide administrative & core CLI utilities
  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    unzip
    zip
    ripgrep
    fd
    btop
    tree
    killall
    pciutils          # lspci
    usbutils          # lsusb
    lm_sensors        # CPU/GPU temps
    libnotify         # notify-send
    wl-clipboard      # wl-copy / wl-paste
    nix-output-monitor # Clean build logs
    nvd               # Package version diff viewer
  ];
}
