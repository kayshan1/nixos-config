{ config, pkgs, ... }:

{
  # Enable OpenGL / Vulkan hardware acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Required for Steam/Proton 32-bit games
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  # Ensures smooth Wayland compositor & Noctalia Greeter framebuffer initialization
  boot.kernelParams = [ "nvidia-drm.fbdev=1" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true; # Prevents sleep/suspend VRAM corruption
    powerManagement.finegrained = false;
    # RTX 3060 Ti (Ampere) works best with open = true on modern drivers
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Gaming & Wayland Environment Optimizations
  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    __GL_GSYNC_ALLOWED = "1";
    __GL_VRR_ALLOWED = "1";
    # Keep CUDA shader cache clean and fast
    __GL_SHADER_DISK_CACHE = "1";
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
  };

  # CUDA Toolkit & Monitoring for AI Agentic Coding
  environment.systemPackages = with pkgs; [
    cudaPackages.cudatoolkit
    nvtopPackages.nvidia
  ];
}
