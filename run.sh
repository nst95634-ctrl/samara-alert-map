#!/usr/bin/env bash
# Запуск приложения «Тревога · Самара»
set -e
cd "$(dirname "$0")"
PORT="${1:-8000}"
echo "🌐 Слушаю https://localhost:$PORT"
python3 -m http.server "$PORT"
