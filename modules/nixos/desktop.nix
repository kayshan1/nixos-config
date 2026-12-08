{ inputs, pkgs, wm, ... }:

{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.luciole.nixosModules.default
    ./wm/${wm}.nix
  ];

  # 1. Universal Super+C / Super+V / Super+X (Copy / Paste / Cut) across all WMs
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        main = {
          leftmeta = "layer(meta_mac)";
        };
        "meta_mac:M" = {
          c = "C-c";
          v = "C-v";
          x = "C-x";
        };
      };
    };
  };

  # 2. Noctalia Shell & Recommended System Services (NetworkManager, Bluetooth, UPower)
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # 3. Noctalia Greeter (greetd login manager)
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor = {
        theme = "Bibata-Modern-Ice";
        size = 24;
        path = pkgs.bibata-cursors;
      };
      keyboard.layout = "us";
    };
  };

  # 4. Luciole File Manager + GVfs (for trash, USB drives, network mounts)
  programs.luciole.enable = true;
  services.gvfs.enable = true;

  # GTK Theme Base (Required for Noctalia's dynamic GTK3/GTK4 Material theming)
  environment.systemPackages = with pkgs; [
    adw-gtk3
    glib # provides gsettings
    grim
    slurp
  ];
}
