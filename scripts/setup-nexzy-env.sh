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
if systemctl is-active --quiet mariadb || systemctl is-active --quiet mysql; then
  sudo mariadb <<EOF
CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO '${DB_USER}'@'localhost';
FLUSH PRIVILEGES;
EOF
  echo "  ✔ Database '${DB_NAME}' and user '${DB_USER}' ready."

  # Automatically import schema if project repo exists
  if [[ -f "${PROJECT_DIR}/backend/schema.sql" ]]; then
    MYSQL_PWD="${DB_PASS}" mariadb -u "${DB_USER}" "${DB_NAME}" < "${PROJECT_DIR}/backend/schema.sql"
    echo "  ✔ Imported schema from ${PROJECT_DIR}/backend/schema.sql"
  else
    echo "  ℹ Schema not imported yet (run manually once cloned: mariadb -u ${DB_USER} -p ${DB_NAME} < backend/schema.sql)"
  fi
else
  echo "  ⚠ MariaDB service is not running. Start it with: sudo systemctl start mariadb"
fi

# 2. Pull Quantized Ollama Models for 8GB VRAM
echo -e "\n[2/4] Pulling Ollama coding models..."
if systemctl is-active --quiet ollama; then
  MODELS=(
    "qwen3.5:9b"          # Primary reasoning & full-stack coding (~6.6 GB)
    "qwen2.5-coder:7b"    # Fast multi-file edits fallback (~4.7 GB)
    "qwen2.5-coder:1.5b"  # Sub-second inline autocomplete (~986 MB)
  )
  FAILED=0
  for model in "${MODELS[@]}"; do
    echo "  -> Pulling ${model}..."
    if ! ollama pull "${model}"; then
      echo "  ✘ Failed to pull ${model}"
      FAILED=1
    fi
  done

  if [ "${FAILED}" -ne 0 ]; then
    echo "  ⚠ One or more models failed to download."
    exit 1
  fi

  # Bake /no_think + 16K context + 8K output limit into custom model
  TMP_MODELFILE="$(mktemp)"
  cat << 'EOF' > "${TMP_MODELFILE}"
FROM qwen3.5:9b
PARAMETER num_ctx 16384
PARAMETER num_predict 8192
PARAMETER temperature 0.1
SYSTEM "/no_think"
EOF
  ollama create nexzy-qwen35 -f "${TMP_MODELFILE}"
  rm -f "${TMP_MODELFILE}"
  echo "  ✔ All models downloaded and 'nexzy-qwen35' created."
else
  echo "  ⚠ Ollama service is not running. Start it with: sudo systemctl start ollama"
  exit 1
fi

# 3. Configure Cline (VS Code) for Ollama & 16k Context Window
echo -e "\n[3/4] Configuring Cline for 16,384-token context window..."
CLINE_STORAGE="$HOME/.config/Code/User/globalStorage/saoudrizwan.claude-dev/settings"
mkdir -p "${CLINE_STORAGE}"

# Write Cline global state defaults only if missing (prevents overwriting existing modes)
if [[ ! -f "${CLINE_STORAGE}/cline_custom_modes.json" ]]; then
  cat << 'EOF' > "${CLINE_STORAGE}/cline_custom_modes.json"
{
  "customModes": []
}
EOF
fi

# Also enforce Ollama + 16k context settings in VS Code user settings if writable
VSCODE_SETTINGS="$HOME/.config/Code/User/settings.json"
if [[ -f "${VSCODE_SETTINGS}" && ! -L "${VSCODE_SETTINGS}" ]]; then
  python3 - "${VSCODE_SETTINGS}" << 'PY'
import json, re, sys

path = sys.argv[1]
with open(path, "r", encoding="utf-8") as f:
    raw = f.read()

# Strip single-line // comments and trailing commas so JSONC parses cleanly
cleaned = re.sub(r'^\s*//.*$', '', raw, flags=re.MULTILINE)
cleaned = re.sub(r',\s*([}\]])', r'\1', cleaned)

try:
    data = json.loads(cleaned) if cleaned.strip() else {}
except json.JSONDecodeError as e:
    print(f"  ⚠ Could not parse {path} ({e}); skipping automatic update.")
    sys.exit(0)

data.update({
    "cline.apiProvider": "ollama",
    "cline.ollamaBaseUrl": "http://127.0.0.1:11434",
    "cline.ollamaModelId": "nexzy-qwen35",
    "cline.ollamaApiOptionsCtxNum": 16384
})

with open(path, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
print("  ✔ Updated writable VS Code settings with Cline 16k Ollama defaults.")
PY
else
  echo "  ℹ VS Code settings.json is missing or managed declaratively (symlink)."
fi

# 4. Verify GPU Acceleration & VRAM Budget
echo -e "\n[4/4] Verifying NVIDIA CUDA & VRAM status..."
if command -v nvidia-smi &> /dev/null; then
  nvidia-smi --query-gpu=name,memory.total,memory.free --format=csv,noheader
else
  echo "  ⚠ nvidia-smi not found."
fi

echo -e "\n============================================================"
echo "  Setup Complete!"
echo "  Note: In VS Code -> Cline -> Gear Icon, confirm:"
echo "    • API Provider: Ollama (http://127.0.0.1:11434)"
echo "    • Model ID: nexzy-qwen35"
echo "    • Context Window Size: 16384"
echo "============================================================"
