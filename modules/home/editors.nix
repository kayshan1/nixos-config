{ pkgs, ... }:

{
  # 1. Zed Editor
  # Kept writable so Noctalia's built-in "zed" template can update ~/.config/zed/themes/noctalia.json
  home.packages = with pkgs; [
    zed-editor
  ];

  # 2. VS Code
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    # Allows extensions
    mutableExtensionsDir = true;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        continue.continue
        saoudrizwan.claude-dev # Install Cline declaratively
        bmewburn.vscode-intelephense-client
        bradlc.vscode-tailwindcss
      ];
      # Noctalia/Material theme syncing to remain writable
      userSettings = {
        "window.titleBarStyle" = "custom";
        "editor.fontFamily" = "'Maple Mono NF', 'JetBrainsMono Nerd Font', monospace";
        "editor.fontLigatures" = true;
        "window.autoDetectColorScheme" = true;

        # Cline Local Ollama + 8GB VRAM Context Cap
        "cline.apiProvider" = "ollama";
        "cline.ollamaBaseUrl" = "http://127.0.0.1:11434";
        "cline.ollamaModelId" = "nexzy-qwen35";   # OR "qwen3.5:9b"
        "cline.ollamaApiOptionsCtxNum" = 16384;
      };
    };
  };

  # Declarative Continue.dev configuration for 8GB VRAM
  home.file.".continue/config.yaml".text = ''
    name: NEXZY Local 8GB Config
    version: 1.0.0
    schema: v1

    models:
      - name: Qwen 3.5 9B (Chat & Edit)
        provider: ollama
        model: nexzy-qwen35
        apiBase: http://127.0.0.1:11434
        defaultCompletionOptions:
          contextLength: 16384
          temperature: 0.1
        roles:
          - chat
          - edit
          - apply

      - name: Qwen 2.5 Coder 1.5B (Autocomplete)
        provider: ollama
        model: qwen2.5-coder:1.5b
        apiBase: http://127.0.0.1:11434
        roles:
          - autocomplete

    context:
      - provider: file
      - provider: codebase
      - provider: diff
      - provider: problems
  '';
}
