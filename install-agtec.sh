#!/usr/bin/env bash
set -euo pipefail

API_DOMAIN="api.agtec.site"
ERP_DOMAIN="erp.agtec.site"
APP_DIR="/var/www/agtec"

echo "=== AGTEC ERP Installer ==="
echo
echo "IMPORTANTE:"
echo "1) Suba este repositório no GitHub (agtec-erp)."
echo "2) Edite este arquivo e troque SEUUSUARIO pelo seu usuário do GitHub."
echo
REPO_URL="https://github.com/SEUUSUARIO/agtec-erp.git"
echo

read -rp "Email (Let's Encrypt): " EMAIL
read -rsp "Senha do Postgres (será criada agora): " POSTGRES_PASSWORD; echo

JWT_SECRET="$(openssl rand -hex 32)"
AUDIT_SECRET="$(openssl rand -hex 64)"

echo "==> Instalando pacotes base..."
sudo apt update -y
sudo apt install -y ca-certificates curl gnupg lsb-release ufw git nginx certbot python3-certbot-nginx

echo "==> Instalando Docker (se necessário)..."
if ! command -v docker >/dev/null 2>&1; then
  sudo install -m 0755 -d /etc/apt/keyrings
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
  echo     "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu     $(. /etc/os-release && echo $VERSION_CODENAME) stable"   | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt update -y
  sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi

echo "==> Firewall..."
sudo ufw allow OpenSSH || true
sudo ufw allow 'Nginx Full' || true
sudo ufw --force enable || true

echo "==> Clonando repo..."
sudo mkdir -p "$APP_DIR"
sudo chown -R "$USER":"$USER" "$APP_DIR"

if [[ -d "$APP_DIR/.git" ]]; then
  cd "$APP_DIR" && git pull
else
  rm -rf "$APP_DIR"
  git clone "$REPO_URL" "$APP_DIR"
  cd "$APP_DIR"
fi

echo "==> Criando .env..."
cat > "$APP_DIR/.env" <<EOF
POSTGRES_DB=agtec_erp
POSTGRES_USER=agtec
POSTGRES_PASSWORD=${POSTGRES_PASSWORD}

API_PORT=3000
NODE_ENV=production

DATABASE_URL=postgresql://agtec:${POSTGRES_PASSWORD}@db:5432/agtec_erp?schema=public

JWT_SECRET=${JWT_SECRET}
AUDIT_HMAC_SECRET=${AUDIT_SECRET}

CORS_ORIGIN=https://${ERP_DOMAIN}
NEXT_PUBLIC_API_BASE=https://${API_DOMAIN}
EOF

echo "==> Configurando NGINX..."
sudo cp -f "$APP_DIR/infra/nginx/api.conf" "/etc/nginx/sites-available/${API_DOMAIN}"
sudo cp -f "$APP_DIR/infra/nginx/erp.conf" "/etc/nginx/sites-available/${ERP_DOMAIN}"
sudo ln -sf "/etc/nginx/sites-available/${API_DOMAIN}" "/etc/nginx/sites-enabled/${API_DOMAIN}"
sudo ln -sf "/etc/nginx/sites-available/${ERP_DOMAIN}" "/etc/nginx/sites-enabled/${ERP_DOMAIN}"
sudo nginx -t
sudo systemctl reload nginx

echo "==> Subindo containers..."
docker compose up -d --build

echo "==> Rodando migração Prisma (deploy)..."
docker exec agtec_api npx prisma migrate deploy || true

echo "==> Gerando SSL..."
sudo certbot --nginx -d "${API_DOMAIN}" -d "${ERP_DOMAIN}"   --non-interactive --agree-tos -m "${EMAIL}" --redirect

echo "=== OK ==="
echo "API: https://${API_DOMAIN}/health"
echo "ERP: https://${ERP_DOMAIN}"
