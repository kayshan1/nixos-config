{ config, lib, pkgs, username, ... }:

# setup-nexzy-env.sh alternative to initialize MariaDB and download your Ollama models

let
  cfg = config.services.nexzyDev;

  nexzyModelfile = pkgs.writeText "Modelfile.nexzy" ''
    FROM qwen3.5:9b
    PARAMETER num_ctx 16384
    PARAMETER num_predict 8192
    PARAMETER temperature 0.1
    SYSTEM "/no_think"
  '';
in
{
  options.services.nexzyDev = {
    enable = lib.mkEnableOption "NEXZY project model loader, custom Modelfile, and DB schema setup";

    projectDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${username}/projects/nexzy";
      description = "Path to the local NEXZY repository.";
    };

    dbName = lib.mkOption {
      type = lib.types.str;
      default = "nexzy_local";
      description = "MariaDB database name (must match dev-services.nix).";
    };

    dbUser = lib.mkOption {
      type = lib.types.str;
      default = "nexzy_dev";
      description = "MariaDB developer username (must match dev-services.nix).";
    };

    dbPassword = lib.mkOption {
      type = lib.types.str;
      default = "nexzy_local_pass";
      description = "MariaDB developer TCP password.";
    };
  };

  config = lib.mkIf cfg.enable {
    # 1. Pre-pull the 3 quantized models into existing services.ollama
    services.ollama.loadModels = [
      "qwen3.5:9b"
      "qwen2.5-coder:7b"
      "qwen2.5-coder:1.5b"
    ];

    # 2. Build custom `nexzy-qwen35` model after base models finish pulling
    systemd.services.ollama-create-nexzy = {
      description = "Create custom nexzy-qwen35 Ollama model";
      wantedBy = [ "multi-user.target" ];
      after = [ "ollama.service" "ollama-model-loader.service" ];
      requires = [ "ollama.service" ];
      wants = [ "ollama-model-loader.service" ];

      path = [ pkgs.ollama ];
      environment.OLLAMA_HOST = "127.0.0.1:11434";

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        User = config.services.ollama.user;
        Group = config.services.ollama.group;
      };

      script = ''
        ollama create nexzy-qwen35 -f ${nexzyModelfile}
      '';
    };

    # 3. Set DB password & import schema whenever `dbstart` (`systemctl start mysql`) runs
    systemd.services.mysql-setup-nexzy = {
      description = "Configure ${cfg.dbUser} password and import NEXZY schema";
      wantedBy = [ "mysql.service" ];
      after = [ "mysql.service" ];
      requires = [ "mysql.service" ];

      path = [ pkgs.mariadb ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };

      script = ''
        mariadb <<'EOF'
        ALTER USER IF EXISTS '${cfg.dbUser}'@'localhost' IDENTIFIED BY '${cfg.dbPassword}';
        FLUSH PRIVILEGES;
        EOF

        SCHEMA_PATH="${cfg.projectDir}/backend/schema.sql"
        if [ -f "$SCHEMA_PATH" ]; then
          TABLE_COUNT=$(mariadb -N -s -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = '${cfg.dbName}';")
          if [ "$TABLE_COUNT" -eq 0 ]; then
            mariadb "${cfg.dbName}" < "$SCHEMA_PATH"
            echo "Imported schema into ${cfg.dbName}."
          fi
        fi
      '';
    };
  };
}
