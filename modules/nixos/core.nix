{ pkgs, lib, username, ... }:

{
  # 1. Nix Settings, Binary Caches & Parallel CPU/RAM Tuning
  nix = {
    daemonCPUSchedPolicy = "idle";
    daemonIOSchedClass = "idle";
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      download-buffer-size = 200000000;

      # Allow wheel users (kay) to use flake nixConfig substituters without warnings
      trusted-users = [ "root" "@wheel" ];

      # Use all CPU threads per job, but cap concurrent jobs to 2 to prevent OOM on 16GB RAM
      cores = 0;
      max-jobs = 2;

      substituters = lib.mkAfter [
        "https://noctalia.cachix.org"
        "https://nixos-cuda.org"
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = lib.mkAfter [
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };
  nixpkgs.config.allowUnfree = true;

  # 2. Bootloader & AppImage Support (Run .AppImage files directly)
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    binfmt.registrations.appimage = {
      wrapInterpreterInShell = false;
      interpreter = "${pkgs.appimage-run}/bin/appimage-run";
      recognitionType = "magic";
      offset = 0;
      mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
      magicOrExtension = ''\x7fELF....AI\x02'';
    };
  };

  # 3. ZRAM Optimization (Ideal for local AI / LLM memory pressure)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 30; # Allocates 50% of RAM as compressed zstd swap
    priority = 100;
  };

  # 2. Add a disk swapfile as an OOM safety net for AI models & games
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 16 * 1024; # 16 GB (adjust to 8 * 1024 if SSD space is tight)
      priority = 10;    # Lower priority so disk is only touched when zram fills up
    }
  ];

  boot.kernel.sysctl = {
    "vm.swappiness" = 180; # Prefer fast ZRAM compression over disk swap
    "vm.page-cluster" = 0;
    "vm.max_map_count" = 2147483642;
  };

  # 4. Locale & Timezone
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_US.UTF-8";

  # 5. Hardware, Storage & Bluetooth
  hardware = {
    bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    enableRedistributableFirmware = true;
  };

  # 6. Periodically TRIM freed blocks on your ext4 SSD
  services.fstrim.enable = true;   # Automatic weekly SSD TRIM
  services.udisks2.enable = true;  # Automount USB/external drives in Luciole & Yazi

  # 7. Automatically prune System + Home Manager generations to the last 2 and run GC
  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep 2";
    };
  };

  # 8. Security & Polkit (Allows GUI apps & Noctalia power actions without friction)
  security = {
    rtkit.enable = true;
    polkit = {
      enable = true;
      enablePkexecWrapper = true;
      extraConfig = ''
        polkit.addRule(function(action, subject) {
          if (subject.isInGroup("users") && (
            action.id == "org.freedesktop.login1.reboot" ||
            action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
            action.id == "org.freedesktop.login1.power-off" ||
            action.id == "org.freedesktop.login1.power-off-multiple-sessions"
          )) {
            return polkit.Result.YES;
          }
        });
      '';
    };
  };

  # 9. Audio (PipeWire)
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # 10. Fonts (Essential for Noctalia icons, Zed, and Kitty)
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    inter
    noto-fonts-color-emoji
  ];

  # 11. User Account
  users.users.${username} = {
    isNormalUser = true;
    extraGroups = [ "wheel" "networkmanager" "video" "render" "mysql" ];
    shell = pkgs.zsh;
  };
  programs.zsh.enable = true;
}
