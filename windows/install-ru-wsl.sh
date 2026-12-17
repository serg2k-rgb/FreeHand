#!/bin/bash
# Run inside WSL: install the Freehand wheel that sits next to this script.
set -euo pipefail
wheel="${1:?wheel path required}"
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if ! command -v uv >/dev/null 2>&1; then
    echo "uv не найден — устанавливаю uv (https://docs.astral.sh/uv/)..."
    if command -v curl >/dev/null 2>&1; then
        curl -LsSf https://astral.sh/uv/install.sh | sh
    elif command -v wget >/dev/null 2>&1; then
        wget -qO- https://astral.sh/uv/install.sh | sh
    else
        echo "Ошибка: нужен curl или wget. Выполните: sudo apt-get update && sudo apt-get install -y curl" >&2
        exit 1
    fi
    export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
fi

uv tool install --force --python 3.12 "$wheel"
echo "Freehand установлен."
