{ pkgs, ... }:

let
  customPhp = pkgs.php83.buildEnv {
    extensions = ({ enabled, all }: enabled ++ (with all; [
      pdo_mysql
      mysqli
      gd
      curl
      mbstring
      zip
      openssl
      xml
      intl
      xdebug
    ]));
    extraConfig = ''
      memory_limit = 512M
      upload_max_filesize = 64M
      display_errors = On
      xdebug.mode = develop,debug
      xdebug.client_host = 127.0.0.1
      xdebug.client_port = 9003
    '';
  };
in
{
  home.packages = with pkgs; [
    # PHP 8.3 Stack
    customPhp
    php83Packages.composer

    # AI TUI Coding Agents
    opencode
    aider-chat

    # Runtimes & Toolchains for AI Agentic Coding (MCP servers, scripts, web)
    nodejs_22
    python3
    uv # Fast Python package/environment manager for AI tools
    gcc
    gnumake
    pkg-config

    # Git, GitHub CLI & API/DB Tools
    gh
    # Change to mycli when error nixpackage is fixed
    (mycli.overridePythonAttrs (old: {
      pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "pycryptodomex" ];
    }))
    httpie
  ];

  # Declarative OpenCode configuration tuned for RTX 3060 Ti (8GB VRAM)
  xdg.configFile."opencode/opencode.json".text = builtins.toJSON {
    "$schema" = "https://opencode.ai";
    model = "ollama/nexzy-qwen35";
    provider.ollama = {
      npm = "@ai-sdk/openai-compatible";
      name = "Ollama (RTX 3060 Ti 8GB)";
      options.baseURL = "http://127.0.0.1:11434/v1";
      models = {
        "nexzy-qwen35" = {
          name = "Qwen 3.5 9B (16K VRAM / No-Think)";
          limit = {
            context = 16384;
            output = 8192;
          };
        };
        "qwen2.5-coder:7b" = {
          name = "Qwen 2.5 Coder 7B (Fast Fallback)";
          limit = {
            context = 16384;
            output = 8192;
          };
        };
      };
    };
  };

  # Declarative Git Configuration
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = true;
      user = {
        name = "kayshan1";
        email = "kayshan.k.shah@gmail.com";
      };
    };
  };
  programs.gh.enable = true;

  # Direnv (Auto-loads per-project dev shells when cd-ing into folders)
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };
}
