# NixOS Modular Flake Configuration

A modular, reproducible **NixOS + Home Manager Flake** configuration engineered for:
- **Multi-WM Wayland Desktop:** Switch seamlessly between **Umbriel**, **Hyprland**, and **Niri** while sharing the full **Noctalia** ecosystem (**Noctalia Shell**, **Noctalia Greeter**, and **Luciole**).
- **Dynamic Material 3 Wallpaper Theming:** Changing a wallpaper automatically propagates color palettes across Noctalia Shell, window borders, GTK3/GTK4, Kitty, Zed, Neovim, and Fastfetch.
- **RTX 3060 Ti (8GB VRAM) Gaming & Local AI:** Tuned NVIDIA open drivers, Steam/Gamescope/Gamemode, CUDA Toolkit, and **Ollama** configured with Flash Attention, `q8_0` KV cache, and 16K context limits to eliminate VRAM spilling.
- **Full-Stack Web & Agentic Coding:** PHP 8.3 (`pdo_mysql`, `mysqli`, `gd`, `curl`, `xdebug`), Composer, MariaDB, Node.js 22, Python/`uv`, **OpenCode**, **Aider**, **Zed**, **VS Code** (Continue + Cline), and an IDE-grade **Neovim** setup.
- **Multi-Host Ready:** Supports multiple machines (`kay-pc` desktop and `kay-laptop`) from a single Git repository.

---

## Table of Contents

1. [Repository Directory Structure](#1-repository-directory-structure)
2. [Module-by-Module Deep Dive](#2-module-by-module-deep-dive)
3. [Fresh Minimal NixOS Installation Guide](#3-fresh-minimal-nixos-installation-guide)
4. [Post-Install Setup (Database, Ollama 8GB VRAM & Neovim)](#4-post-install-setup-database-ollama-8gb-vram--neovim)
5. [Daily Maintenance, Upgrades & Switching WMs](#5-daily-maintenance-upgrades--switching-wms)
6. [Keybindings Reference](#6-keybindings-reference)
7. [How to Extend: Adding Modules, Packages & Hosts](#7-how-to-extend-adding-modules-packages--hosts)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Repository Directory Structure

```text
~/nixos-config/
├── flake.nix                          # Flake inputs, multi-host & multi-WM builder (mkHost)
├── flake.lock                         # Pinned dependency revisions for reproducible builds
├── README.md                          # This documentation
├── hosts/
│   ├── desktop/                       # Primary Workstation (kay-pc - RTX 3060 Ti)
│   │   ├── default.nix                # Host-specific module imports (includes nvidia.nix)
│   │   └── hardware-configuration.nix # Hardware & filesystem UUIDs (generated per machine)
│   └── laptop/                        # Secondary Machine (kay-laptop)
│       ├── default.nix                # Laptop-specific module imports & power profiles
│       └── hardware-configuration.nix # Laptop hardware & filesystem UUIDs
├── modules/
│   ├── nixos/                         # System-level NixOS modules (require sudo/root)
│   │   ├── core.nix                   # Nix settings, Cachix, ZRAM, PipeWire, Polkit, user account
│   │   ├── nvidia.nix                 # RTX 3060 Ti drivers, CUDA, Wayland & Steam/Gamemode
│   │   ├── desktop.nix                # Shared Noctalia Shell, Greeter, Luciole & dynamic WM loader
│   │   ├── packages.nix               # System CLI tools, nh (Nix Helper), & Helium Browser
│   │   ├── flatpak.nix                # Declarative Flatpak management & GTK theme overrides
│   │   ├── dev-services.nix           # Background daemons: Ollama (CUDA 8GB) & MariaDB
│   │   ├── docker.nix                 # Docker container runtime & user group permissions
│   │   └── wm/                        # System-level Wayland compositor modules
│   │       ├── umbriel.nix            # Umbriel WM system enablement
│   │       ├── hyprland.nix           # Hyprland WM system enablement
│   │       └── niri.nix               # Niri WM + xwayland-satellite
│   └── home/                          # User-level Home Manager modules
│       ├── default.nix                # Home Manager entry point & module aggregator
│       ├── packages.nix               # User media & CLI utilities (mpv, imv, jq, bat, eza)
│       ├── dev-env.nix                # PHP 8.3, Node 22, Python/uv, Git, gh, OpenCode & Aider
│       ├── noctalia.nix               # Noctalia Shell config & Material 3 wallpaper templates
│       ├── shell.nix                  # Zsh, Powerlevel10k, fzf-tab, zoxide, aliases & wm-switch
│       ├── p10k.zsh                   # Custom Powerlevel10k rainbow configuration (ANSI themed)
│       ├── fastfetch.nix              # Custom hardware & Ollama status card (writable seed)
│       ├── terminals.nix              # Kitty terminal wired to Noctalia dynamic colors
│       ├── editors.nix                # Zed Editor & VS Code (Continue, Cline, Intelephense)
│       ├── neovim.nix                 # Neovim binary, LSPs, formatters & debuggers
│       ├── nvim-config/
│       │   └── init.lua               # Lazy.nvim plugins, DAP, CodeCompanion & live theme watcher
│       ├── xdg.nix                    # Default MIME app associations, XDG dirs & Qt Wayland
│       ├── yazi.nix                   # Yazi TUI file manager, LazyGit & Tealdeer
│       └── wm/                        # User-level Wayland compositor configs
│           ├── default.nix            # Conditionally loads Hyprland or Niri user config
│           ├── hyprland.nix           # Hyprland keybinds, NVIDIA env & Noctalia borders
│           └── niri.nix               # Niri KDL layout, keybinds & Noctalia include
└── scripts/
    └── setup-nexzy-env.sh             # Post-install script: MariaDB, Ollama models & Cline 16K
```

---

## 2. Module-by-Module Deep Dive

### Flake & Hosts
- **`flake.nix`**: Defines all external inputs (`nixpkgs-unstable`, `home-manager`, `nix-flatpak`, `umbriel`, `noctalia`, `noctalia-greeter`, `luciole`, `helium`). Uses a `mkHost` helper function to expose build targets for every host and compositor (`kay-pc`, `umbriel`, `hyprland`, `niri`, `kay-laptop`, etc.).
- **`hosts/desktop/default.nix` & `hosts/laptop/default.nix`**: Host-specific entry points that pair each machine's `hardware-configuration.nix` with its appropriate hardware modules (e.g., `nvidia.nix` on desktop vs. `power-profiles-daemon` on laptop).

### System Modules (`modules/nixos/`)
- **`core.nix`**: Configures Flakes, automatic store optimization, `nix-community` Cachix binary cache, 200 MB download buffer, `zstd` ZRAM swap (50% RAM, `vm.swappiness = 180`), `vm.max_map_count` for gaming, PipeWire audio, Bluetooth, `udisks2` automounting, `fstrim`, `appimage-run` binfmt registration, Polkit power rules, Nerd Fonts, and your `kay` user account.
- **`nvidia.nix`**: Enables NVIDIA open kernel modules (`hardware.nvidia.open = true`) for Ampere (RTX 3060 Ti), DRM modesetting + `nvidia-drm.fbdev=1` for Wayland stability, persistent shader disk cache, G-Sync/VRR flags, Steam + Gamescope, Gamemode, CUDA Toolkit, and `nvtop`.
- **`desktop.nix`**: Enables **Noctalia Shell** (with NetworkManager, Bluetooth, and UPower integration), **Noctalia Greeter** (with `Bibata-Modern-Ice` cursor), **Luciole** file manager + `gvfs`, and dynamically imports `./wm/${wm}.nix`.
- **`packages.nix`**: Installs **Helium Browser** with Wayland Ozone flags, `nh` (Nix Helper) with automatic weekly garbage collection (`--keep-since 7d --keep 5`), and core diagnostic CLI tools (`git`, `ripgrep`, `fd`, `btop`, `pciutils`, `usbutils`, `lm_sensors`, `nvd`).
- **`flatpak.nix`**: Uses `nix-flatpak` to declaratively install Flathub apps (`Flatseal`), schedule weekly updates, and expose GTK3/GTK4/icon paths so Flatpaks inherit Noctalia themes.
- **`dev-services.nix`**: Runs **Ollama (`ollama-cuda`)** with strict 8GB VRAM environment variables (`OLLAMA_FLASH_ATTENTION=1`, `OLLAMA_KV_CACHE_TYPE=q8_0`, `OLLAMA_CONTEXT_LENGTH=16384`, `OLLAMA_MAX_LOADED_MODELS=1`) and **MariaDB** with the `nexzy_local` database pre-created.

### Home Manager Modules (`modules/home/`)
- **`noctalia.nix`**: Configures Noctalia Shell in dark Material 3 wallpaper-extraction mode (`m3-content`), automatically generating live themes for `gtk3`, `gtk4`, `kitty`, `zed`, `neovim`, `fastfetch`, and the active compositor (`hyprland` or `niri`).
- **`shell.nix` & `p10k.zsh`**: Configures **Zsh** with Powerlevel10k Instant Prompt, `zsh-fzf-tab` interactive completion previews, `fzf` (`Ctrl+R`/`Ctrl+T`), `zoxide` (`cd` replacement), extended syntax highlighting, custom `search` and `wm-switch` functions, and `nh` shortcuts.
- **`fastfetch.nix`**: Generates a custom hardware & local Ollama status card (`~/.config/fastfetch/config.jsonc`) seeded as a writable file so Noctalia can theme it dynamically.
- **`terminals.nix`**: Configures **Kitty** (`JetBrainsMono Nerd Font`) and includes `~/.config/kitty/noctalia.conf` for live wallpaper color syncing.
- **`editors.nix`**: Installs **Zed Editor** (left writable for Noctalia's `zed` template) and **VS Code** with declarative extensions (`Continue`, `Cline`, `Intelephense`, `Tailwind CSS`) plus `~/.continue/config.yaml` wired to `nexzy-qwen35`.
- **`neovim.nix` & `nvim-config/init.lua`**: Bundles LSPs (`intelephense`, `ts_ls`, `nil_ls`, `lua_ls`, `tailwindcss`, `html`, `cssls`, `jsonls`, `bashls`), formatters (`alejandra`, `stylua`, `prettierd`, `php-cs-fixer`), and debuggers (`vscode-js-debug`), paired with a writable `init.lua` featuring `lazy.nvim`, Telescope, Neo-tree, Treesitter, Blink completion, Conform, `nvim-dap`, CodeCompanion (Ollama), and a `libuv` file watcher for live Noctalia theme reloads.
- **`dev-env.nix`**: Installs custom PHP 8.3 (`pdo_mysql`, `mysqli`, `gd`, `curl`, `mbstring`, `zip`, `openssl`, `xml`, `intl`, `xdebug`), Composer, Node.js 22, Python 3, `uv`, `gh`, `mycli`, `httpie`, `direnv` (`nix-direnv`), **OpenCode** (configured for `nexzy-qwen35`), and **Aider**.
- **`xdg.nix`**: Sets default MIME handlers (Helium Browser, Luciole, Zed, `mpv`, `imv`), creates XDG user directories, and enables Qt Wayland theming (`qtct`).
- **`yazi.nix`**: Configures **Yazi** (`yy` shell wrapper with directory-on-exit), `lazygit`, `tealdeer` (`tldr`), and media thumbnailers.

---
