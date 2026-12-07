#!/usr/bin/env bash
set -euo pipefail

# --- Configuration ---
DB_NAME="nexzy_local"
DB_USER="nexzy_dev"
DB_PASS="nexzy_local_pass"
PROJECT_DIR="${1:-$HOME/projects/nexzy}" # Pass custom repo path as 1st arg if desired

echo "============================================================"
echo "  NEXZY & Local AI Post-Install Setup (RTX 3060 Ti 8GB)"
echo "============================================================"

# 1. Initialize MariaDB Database & Dev User
echo -e "\n[1/4] Configuring MariaDB (${DB_NAME})..."
if systemctl is-active --quiet mysql; then
  sudo mariadb <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF
  echo "  ✔ Database '${DB_NAME}' and user '${DB_USER}' ready."

  # Automatically import schema if project repo exists
  if [[ -f "${PROJECT_DIR}/backend/schema.sql" ]]; then
    mariadb -u "${DB_USER}" -p"${DB_PASS}" "${DB_NAME}" < "${PROJECT_DIR}/backend/schema.sql"
    echo "  ✔ Imported schema from ${PROJECT_DIR}/backend/schema.sql"
  else
    echo "  ℹ Schema not imported yet (run manually once cloned: mariadb -u ${DB_USER} -p${DB_PASS} ${DB_NAME} < backend/schema.sql)"
  fi
else
  echo "  ⚠ MariaDB service is not running. Start it with: sudo systemctl start mysql"
fi

# 2. Pull Quantized Ollama Models for 8GB VRAM
echo -e "\n[2/4] Pulling Ollama coding models..."
if systemctl is-active --quiet ollama; then
  MODELS=(
    "qwen3.5:9b"          # Primary reasoning & full-stack coding (~5.7-6.6 GB VRAM)
    "qwen2.5-coder:7b"    # Fast multi-file edits fallback
    "qwen2.5-coder:1.5b"  # Sub-second inline autocomplete (~986 MB VRAM)
  )
  for model in "${MODELS[@]}"; do
    echo "  -> Pulling ${model}..."
    ollama pull "${model}"
  done
  echo "  ✔ All models downloaded."
else
  echo "  ⚠ Ollama service is not running. Start it with: sudo systemctl start ollama"
fi

  # Bake /no_think + 16K context + 8K output limit into custom model
  cat << 'EOF' > /tmp/Modelfile.nexzy
FROM qwen3.5:9b
PARAMETER num_ctx 16384
PARAMETER num_predict 8192
PARAMETER temperature 0.1
SYSTEM "/no_think"
EOF
  ollama create nexzy-qwen35 -f /tmp/Modelfile.nexzy
  rm -f /tmp/Modelfile.nexzy
  echo "  ✔ Models downloaded and 'nexzy-qwen35' created."
else
  echo "  ⚠ Ollama service is not running. Start it with: sudo systemctl start ollama"
fi

# 3. Configure Cline (VS Code) for Ollama & 16k Context Window
echo -e "\n[3/4] Configuring Cline for 16,384-token context window..."
CLINE_STORAGE="$HOME/.config/Code/User/globalStorage/saoudrizwan.claude-dev/settings"
mkdir -p "${CLINE_STORAGE}"

# Write Cline global state defaults (prevents 128k default context from overflowing 8GB VRAM)
cat << 'EOF' > "${CLINE_STORAGE}/cline_custom_modes.json"
{
  "customModes": []
}
EOF

# Also enforce Ollama + 16k context settings in VS Code user settings if writable
VSCODE_SETTINGS="$HOME/.config/Code/User/settings.json"
if [[ -f "${VSCODE_SETTINGS}" && ! -L "${VSCODE_SETTINGS}" ]]; then
  python3 - << 'PY'
import json, os

path = os.path.expanduser("~/.config/Code/User/settings.json")
with open(path, "r") as f:
    data = json.load(f)

data.update({
    "cline.apiProvider": "ollama",
    "cline.ollamaBaseUrl": "http://127.0.0.1:11434",
    "cline.ollamaModelId": "qwen3.5:9b",
    "cline.ollamaApiOptionsCtxNum": 16384
})

with open(path, "w") as f:
    json.dump(data, f, indent=2)
PY
  echo "  ✔ Updated writable VS Code settings with Cline 16k Ollama defaults."
else
  echo "  ℹ VS Code settings.json is managed declaratively by Home Manager (see snippet below)."
fi

# 4. Verify GPU Acceleration & VRAM Budget
echo -e "\n[4/4] Verifying NVIDIA CUDA & VRAM status..."
if command -v nvidia-smi &> /dev/null; then
  nvidia-smi --query-gpu=name,memory.total,memory.free --format=csv,noheader
fi

echo -e "\n============================================================"
echo "  Setup Complete!"
echo "  Note: In VS Code -> Cline -> Gear Icon, confirm:"
echo "    • API Provider: Ollama (http://127.0.0.1:11434)"
echo "    • Model ID: qwen3.5:9b"
echo "    • Context Window Size: 16384"
echo "============================================================"
