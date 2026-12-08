{
  description = "Modular NixOS Flake: RTX 3060 Ti + Umbriel + Noctalia + Local AI/Dev";

  # Used immediately on fresh installs before nix.settings is activated
  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://cache.nixos-cuda.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative Flatpak Management
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Noctalia Ecosystem: Omit nixpkgs.follows & track /cachix to use pre-built binaries
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    luciole.url = "github:noctalia-dev/luciole";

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
