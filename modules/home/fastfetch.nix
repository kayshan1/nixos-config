{ pkgs, lib, ... }:

let
  fastfetchConfig = (pkgs.formats.json { }).generate "fastfetch.jsonc" {
    logo = {
      source = ./nixos.png;
      type = "kitty-direct";
      height = 10;
      width = 20;
      padding = {
        top = 2;
        left = 2;
      };
    };

    display = {
      separator = "   ";
      color = {
        keys = "blue";  #35
        title = "cyan"; #95
      };
    };

    modules = [
      "title"
      {
        type = "separator";
        string = "─";
      }
      {
        type = "os";
        key = " OS     ";
        format = "{2} ({12})";
        #keyColor = "31";
      }
      {
        type = "kernel";
        key = "  ";
        format = "{1} {2}";
        #keyColor = "31";
      }
      {
        type = "packages";
        key = " ├ 󰏖 ";
        keyColor = "31";
        #keyColor = "31";
      }
      {
        type = "shell";
        key = "  ";
        #keyColor = "31";
      }
      "break"
      {
        type = "wm";
        key = " WM     ";
        format = "{1} ({2})";
        #keyColor = "32";
      }
      {
        type = "wmtheme";
        key = " ├ 󰉼 ";
        #keyColor = "32";
      }
      {
        type = "icons";
        key = " ├ 󰀻 ";
        #keyColor = "32";
      }
      {
        type = "cursor";
        key = " ├  ";
        #keyColor = "32";
      }
      {
        type = "terminal";
        key = " ├  ";
        #keyColor = "32";
      }
      {
        type = "terminalfont";
        key = " └  ";
        #keyColor = "32";
      }
      "break"
      {
        type = "host";
        format = "{5} {1} Type {2}";
        key = "PC   ";
        #keyColor = "33";
      }
      {
        type = "cpu";
        key = " ├  ";
        format = "{1} ({3}C/{4}T)";
        #keyColor = "33";
      }
      {
        type = "gpu";
        key = " ├ 󰢮 GPU ";
        format = "{2} ({6})";
        #keyColor = "33";
      }
      {
        type = "memory";
        key = " ├  ";
        format = "{1} / {2} ({3})";
        #keyColor = "33";
      }
      {
        type = "swap";
        key = " ├  ";
        format = "{1} / {2} ({3})";
        #keyColor = "33";
      }
      {
        type = "disk";
        key = " ├ 󰋊 ";
        folders = "/";
        #keyColor = "33";
      }
      {
        type = "monitor";
        key = " └  ";
        keyColor = "33";
        #keyColor = "33";
      }
      "break"
      {
        type = "command";
        key = "   ├  AI     ";
        text = "ollama list 2>/dev/null | awk 'NR>1 {printf \"%s \", $1}' || echo 'Ollama offline'";
        #keyColor = "34";
      }
      {
        type = "uptime";
        key = "   Uptime ";
      }
      "break"
      {
        type = "colors";
        symbol = "circle";
      }
    ];
  };
in
{
  programs.fastfetch.enable = true;

  home.activation.initFastfetchConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -f "$HOME/.config/fastfetch/config.jsonc" ]; then
      mkdir -p "$HOME/.config/fastfetch"
      cp ${fastfetchConfig} "$HOME/.config/fastfetch/config.jsonc"
      chmod 644 "$HOME/.config/fastfetch/config.jsonc"
    fi
  '';
}
