{ pkgs, lib, ... }:

{
  # 1. Local AI Engine: Ollama with NVIDIA CUDA Acceleration
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # Optional: Pre-pull coding models on startup or manage via CLI
    # loadModels = [ "qwen2.5-coder:7b" ];

    # Ollama tuned strictly for RTX 3060 Ti (8GB VRAM)
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "16384"; # Overrides the tiny 4K default on 8GB GPUs
      OLLAMA_FLASH_ATTENTION = "1";    # Essential to fit 32K context inside 8GB VRAM
      OLLAMA_KV_CACHE_TYPE = "q8_0";   # Halves context VRAM usage with virtually zero quality loss
      OLLAMA_MAX_LOADED_MODELS = "1";  # Prevents swapping models in/out of VRAM
      OLLAMA_KEEP_ALIVE = "15m";        # Unloads VRAM 15 mins after coding so games get full 8GB
    };
  };

  # 2. MariaDB Database Server (On-Demand for faster boot & gaming)
  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
    ensureDatabases = [ "nexzy_local" ];
    ensureUsers = [
      {
        name = "nexzy_dev";
        ensurePermissions = {
          "nexzy_local.*" = "ALL PRIVILEGES";
        };
      }
    ];
  };

  # Prevent MariaDB from starting at boot; start manually via `dbstart`
  systemd.services.mysql.wantedBy = lib.mkForce [ ];
}
