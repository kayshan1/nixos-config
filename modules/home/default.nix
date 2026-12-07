{ username, ... }:

{
  imports = [
    ./packages.nix
    ./dev-env.nix
    ./noctalia.nix
    ./shell.nix
    ./fastfetch.nix
    ./terminals.nix
    ./editors.nix
    ./xdg.nix
    ./yazi.nix
  ];

  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";
  };

  programs.home-manager.enable = true;
}
