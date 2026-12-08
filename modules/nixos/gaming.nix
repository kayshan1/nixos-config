{ pkgs, ... }:

{
  # Gaming & Low-Latency Steam Optimizations
  programs.steam = {
  enable = true;
  gamescopeSession.enable = true;
  extraCompatPackages = with pkgs; [
    proton-ge-bin # Latest GloriousEggroll Proton with bleeding-edge game fixes
    ];
  };

  # Tune GameMode to automatically set CPU governor to 'performance' during games
  programs.gamemode = {
    enable = true;
    settings = {
      general = {
        renice = 10;
        ioprio = 0;
      };
      gpu = {
        apply_gpu_optimisations = "accept-responsibility";
        gpu_device = 0;
        nv_powermizer_mode = 1; # Forces RTX 3060 Ti into 'Prefer Maximum Performance' while gaming
      };
    };
  };
}
