{ pkgs, ... }:

{
  # 1. Local AI Engine: Ollama with NVIDIA CUDA Acceleration
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    acceleration = "cuda";
    # Optional: Pre-pull coding models on startup or manage via CLI
    # loadModels = [ "qwen2.5-coder:7b" ];

    # Ollama tuned strictly for RTX 3060 Ti (8GB VRAM)
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_CONTEXT_LENGTH = "16384";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_KEEP_ALIVE = "15m";
    };
  };

  # 2. MariaDB Database Server
  services.mysql = {
    enable = true;
    package = pkgs.mariadb;
    ensureDatabases = [ "nexzy_local" ];
  };
}
