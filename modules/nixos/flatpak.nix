{ inputs, ... }:

{
  imports = [
    inputs.nix-flatpak.nixosModules.nix-flatpak
  ];

  services.flatpak = {
    enable = true;
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
    uninstallUnmanaged = false; # Set to true if you want Nix to remove manually installed Flatpaks

    # Add your desired Flatpak App IDs here
    packages = [
      #"com.github.tchx84.Flatseal" # Manage Flatpak permissions easily
      # "com.obsproject.Studio"
      # "com.discordapp.Discord"
    ];

    # Allow Flatpak apps to read Noctalia's dynamic GTK themes & cursors
    overrides.global.Context.filesystems = [
      "xdg-config/gtk-3.0:ro"
      "xdg-config/gtk-4.0:ro"
      "~/.themes:ro"
      "~/.icons:ro"
    ];
  };
}
