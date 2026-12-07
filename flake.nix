{
  description = "Modular NixOS Flake: RTX 3060 Ti + Umbriel + Noctalia + Local AI/Dev";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Flatpak Management
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Noctalia Ecosystem
    umbriel = {
      url = "github:noctalia-dev/umbriel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Helium Browser
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      system = "x86_64-linux";
      username = "kay";
      hostname = "kay-pc";
      defaultWm = "umbriel"; # Options: "umbriel" | "hyprland" | "niri"

      mkHost = wm:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs username hostname wm; };
          modules = [
            ./hosts/desktop
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs username wm; };
                users.${username} = import ./modules/home;
              };
            }
          ];
        };
    in
    {
      nixosConfigurations = {
        ${hostname} = mkHost defaultWm;
        umbriel = mkHost "umbriel";
        hyprland = mkHost "hyprland";
        niri = mkHost "niri";
      };
    };
}
