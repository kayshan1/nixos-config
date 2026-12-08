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
    open = true; # Recommended for RTX 3060 Ti (Ampere)
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Wayland Environment Optimizations
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    __GL_GSYNC_ALLOWED = "1";
    __GL_VRR_ALLOWED = "1";
    __GL_SHADER_DISK_CACHE = "1"; # Keep CUDA shader cache clean and fast
    __GL_SHADER_DISK_CACHE_SKIP_CLEANUP = "1";
    __GL_SHADER_DISK_CACHE_SIZE = "10737418240"; # 10 GB shader cache (prevents stutter across large games)
    PROTON_ENABLE_WAYLAND = "1"; # Native Wayland windowing for newer Proton builds (lower latency, no XWayland overhead)

  };

  # CUDA Toolkit & Monitoring for AI Agentic Coding
  environment.systemPackages = with pkgs; [
    #cudaPackages.cudatoolkit
    nvtop
  ];
}
