{ pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yy"; # Typing `yy` opens Yazi and cd's into your chosen folder on quit
    settings = {
      mgr = {
        ratio = [ 1 4 3 ];
        sort_by = "natural";
        sort_sensitive = false;
        sort_dir_first = true;
        show_hidden = true;
        show_symlink = true;
      };
      preview = {
        max_width = 1000;
        max_height = 1000;
        image_filter = "triangle";
        image_quality = 80;
      };
      opener = {
        edit = [
          { run = ''zeditor "$@"''; orphan = true; desc = "Open in Zed"; }
        ];
        play = [
          { run = ''mpv --force-window "$@"''; orphan = true; desc = "Play in mpv"; }
        ];
      };
    };
    keymap = {
      mgr.prepend_keymap = [
        { on = [ "<C-s>" ]; run = ''shell "$SHELL" --block --confirm''; desc = "Open shell here"; }
        { on = [ "g" "i" ]; run = "shell 'lazygit' --block --confirm"; desc = "Open LazyGit"; }
        { on = [ "g" "n" ]; run = "cd ~/nixos-config"; desc = "Go to NixOS config"; }
        { on = [ "g" "p" ]; run = "cd ~/projects"; desc = "Go to projects"; }
        { on = [ "g" "w" ]; run = "cd ~/Pictures/Wallpapers"; desc = "Go to wallpapers"; }
      ];
    };
  };

  # Companion TUI tools from ZaneyOS
  programs.lazygit = {
    enable = true;
    settings.gui.nerdFontsVersion = "3";
  };

  programs.tealdeer = {
    enable = true;
    settings = {
      display.compact = false;
      updates.auto_update = true;
    };
  };

  # Thumbnailers for Yazi video/PDF/archive previews
  home.packages = with pkgs; [
    ffmpegthumbnailer
    poppler-utils
    p7zip
  ];
}
