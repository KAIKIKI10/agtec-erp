#!/usr/bin/env bash
set -euo pipefail

APP_DIR="/var/www/agtec"
cd "$APP_DIR"
git pull
docker compose up -d --build
docker image prune -f >/dev/null 2>&1 || true
echo "Deploy concluído."
