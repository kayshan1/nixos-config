{ pkgs, lib, ... }:

{
  # 1. Fuzzy Finder (Ctrl+R history search, Ctrl+T file search, Alt+C directory jump)
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --hidden --follow --exclude .git";
    fileWidget.command = "fd --type f --hidden --follow --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --follow --exclude .git";
  };

  # 2. Zoxide (Smart directory jumping)
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  # 3. Starship Prompt (Disabled in favor of Powerlevel10k)
  programs.starship = {
    enable = false;
    enableZshIntegration = false;
  };

  # 4. Fully Customized Zsh with Powerlevel10k
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestion.enable = true;

    # Extra syntax highlighters
    syntaxHighlighting = {
      enable = true;
      highlighters = [ "main" "brackets" "pattern" "regexp" "root" "line" ];
    };
    historySubstringSearch.enable = true;

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    plugins = [
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = ./.; # Loads p10k.zsh from modules/home/
        file = "p10k.zsh";
      }
    ];

    shellAliases = {
      # Modern CLI replacements
      ls = "eza --icons --group-directories-first";
      ll = "eza -lh --icons --group-directories-first --git";
      la = "eza -lah --icons --group-directories-first --git";
      tree = "eza --tree --icons";
      cat = "bat --paging=never";
      cd = "z";

      # Search aliases
      grep = "rg --smart-case";
      ff = "fd --hidden --follow --exclude .git";
      fkill = "ps aux | fzf | awk '{print $2}' | xargs -r kill -9";

      # NixOS management (powered by nh)
      nrs = "nh os switch";
      nrb = "nh os build";
      nrt = "nh os test";
      nfu = "nh os switch --update";
      ngc = "nh clean all --keep 5";

      # Git shortcuts
      gs = "git status -s";
      gd = "git diff";
      gl = "git log --oneline --graph --decorate -n 15";
      ga = "git add .";
      gc = "git commit -m";

      # Local AI & GPU monitoring
      gpu = "nvidia-smi";
      vram = "watch -n 1 nvidia-smi";
      ai = "opencode";

      # Database on-demand controls (MariaDB)
      dbstart = "sudo systemctl start mysql && echo '✔ MariaDB started'";
      dbstop = "sudo systemctl stop mysql && echo '🛑 MariaDB stopped'";
      dbstatus = "systemctl status mysql --no-pager";
    };

    initContent = lib.mkMerge [
      # Enable Powerlevel10k instant prompt at the very top of .zshrc
      (lib.mkBefore ''
        if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
          source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
        fi
      '')

      # Keybindings, completion styles, search helper, and wm-switch function
      ''
        # Word & history navigation keybindings
        bindkey "\eh" backward-word
        bindkey "\ej" down-line-or-history
        bindkey "\ek" up-line-or-history
        bindkey "\el" forward-word

        # Case-insensitive & partial-word tab completion
        zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
        zstyle ':fzf-tab:*' fzf-flags --height=40% --layout=reverse --border

        # Interactive content search with ripgrep + fzf + bat preview
        search() {
          rg --color=always --line-number --no-heading --smart-case "''${*:-}" |
            fzf --ansi \
                --color "hl:-1:underline,hl+:-1:underline:reverse" \
                --delimiter : \
                --preview 'bat --color=always {1} --highlight-line {2}' \
                --preview-window 'up,60%,border-bottom,+{2}+3/3,~3'
        }

        # Switch active Wayland compositor permanently (umbriel | hyprland | niri)
        wm-switch() {
          local target="$1"
          local flake_file="$HOME/nixos-config/flake.nix"

          if [[ "$target" != "umbriel" && "$target" != "hyprland" && "$target" != "niri" ]]; then
            echo "Usage: wm-switch <umbriel|hyprland|niri>"
            return 1
          fi

          if [[ ! -f "$flake_file" ]]; then
            echo "Error: $flake_file not found."
            return 1
          fi

          echo "🔄 Switching default WM to '$target' in flake.nix..."
          sed -i "s/defaultWm = \"[^\"]*\";/defaultWm = \"$target\";/" "$flake_file"
          git -C "$HOME/nixos-config" add flake.nix
          nh os switch
        }
      ''
    ];
  };
}
