{ inputs, pkgs, ... }:

{
  imports = [
    inputs.noctalia.nixosModules.default
    inputs.noctalia-greeter.nixosModules.default
    inputs.luciole.nixosModules.default
    ./wm/${wm}.nix
  ];

  # 2. Noctalia Shell & Recommended System Services (NetworkManager, Bluetooth, UPower)
  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };

  # 3. Noctalia Greeter (greetd login manager)
  services.displayManager.noctalia-greeter = {
    enable = true;
    settings = {
      cursor.size = 24;
      keyboard.layout = "us";
    };
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
    };
  };

  # 4. Luciole File Manager + GVfs (for trash, USB drives, network mounts)
  programs.luciole.enable = true;
  services.gvfs.enable = true;

  # GTK Theme Base (Required for Noctalia's dynamic GTK3/GTK4 Material theming)
  environment.systemPackages = with pkgs; [
    adw-gtk3
    glib # provides gsettings
    wl-clipboard
    grim
    slurp
  ];
}
