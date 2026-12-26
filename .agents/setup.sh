#!/usr/bin/env bash
# Idempotent environment setup for SCA_THESIS_Update (Server + ESP32 firmware tooling).
set -euo pipefail

# --- Server (FastAPI) + Python tools ---
pip install --no-input --quiet fastapi uvicorn cryptography pydantic zeroconf requests

# --- arduino-cli + ESP32 core (README pins 2.0.14) + libs ---
mkdir -p "$HOME/.local/bin"
export PATH="$HOME/.local/bin:$PATH"
if ! command -v arduino-cli >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/arduino/arduino-cli/master/install.sh | BINDIR="$HOME/.local/bin" sh
fi
sed -i '/case \$- in/,/esac/d' ~/.bashrc 2>/dev/null || true
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' ~/.bashrc || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

arduino-cli config init >/dev/null 2>&1 || true
arduino-cli config add board_manager.additional_urls https://espressif.github.io/arduino-esp32/package_esp32_index.json >/dev/null 2>&1 || true
if ! arduino-cli core list | grep -q '^esp32:esp32 *2\.0\.14'; then
  arduino-cli core update-index
  arduino-cli core install esp32:esp32@2.0.14
fi
arduino-cli lib list | grep -q '^ArduinoJson' || arduino-cli lib install ArduinoJson
echo "setup OK"
