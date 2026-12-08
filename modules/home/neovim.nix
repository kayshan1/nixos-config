{ pkgs, lib, ... }:

let
  phpDebugAdapter = "${pkgs.vscode-extensions.xdebug.php-debug}/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js";

  nixPathsLua = pkgs.writeText "nix-paths.lua" ''
    return {
      php_debug_adapter = "${phpDebugAdapter}",
    }
  '';
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Bundle all LSP servers, formatters, and Tree-sitter compilers declaratively via Nix
    extraPackages = with pkgs; [
      # Language Servers (PHP, TS/React, Nix, JSON, Tailwind, Bash, Lua)
      intelephense
      typescript-language-server
      vscode-langservers-extracted
      tailwindcss-language-server
      nil
      lua-language-server
      bash-language-server

      # Formatters & Linters
      stylua
      alejandra
      prettierd
      php83Packages.php-cs-fixer

      # Debuggers (JS/TS & PHP Xdebug adapter + Node runtime)
      vscode-js-debug
      vscode-extensions.xdebug.php-debug
      nodejs_22
      php83Extensions.xdebug

      # Core Dependencies for Telescope, Treesitter & Clipboard
      ripgrep
      fd
      gcc
      gnumake
      tree-sitter
    ];
  };

  home.activation.initNeovimConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "$HOME/.config/nvim/colors" "$HOME/.config/nvim/lua"

    # Always keep the Nix store path up to date after rebuilds
    cp -f ${nixPathsLua} "$HOME/.config/nvim/lua/nix-paths.lua"
    chmod 644 "$HOME/.config/nvim/lua/nix-paths.lua"

    if [ ! -f "$HOME/.config/nvim/init.lua" ]; then
      cp ${./nvim-config/init.lua} "$HOME/.config/nvim/init.lua"
      chmod 644 "$HOME/.config/nvim/init.lua"
    fi
  '';
}
