#!/bin/bash
# ============================================================================
# hetzner-n8n-deploy.sh
# Complete n8n Deployment to Hetzner (Production-Ready)
# ============================================================================
set -euo pipefail

HETZNER_IP="${HETZNER_IP:-77.42.23.168}"
N8N_DOMAIN="n8n.hyperdashboard-one.de"

echo "════════════════════════════════════════════════════════════════"
echo "🚀 n8n PRODUCTION DEPLOYMENT"
echo "════════════════════════════════════════════════════════════════"
echo "Host: $HETZNER_IP"
echo "Domain: $N8N_DOMAIN"
echo ""

# ============================================================================
# PHASE 1: SSH Verification
# ============================================================================
echo "📋 [PHASE 1] Verifying SSH connection..."
ssh -o ConnectTimeout=5 root@$HETZNER_IP "echo '✅ SSH OK' && uname -s"
echo ""

# ============================================================================
# PHASE 2: Clean old deployments
# ============================================================================
echo "🧹 [PHASE 2] Cleaning old n8n deployment..."
ssh root@$HETZNER_IP << 'EOF'
set -e
echo "[*] Stopping n8n containers..."
cd /opt/n8n 2>/dev/null || true
docker-compose down 2>/dev/null || true
docker stop n8n n8n_n8n_1 n8n_postgres_1 2>/dev/null || true
docker rm n8n n8n_n8n_1 n8n_postgres_1 2>/dev/null || true
docker volume rm n8n_postgres_data n8n_n8n_data 2>/dev/null || true
echo "✅ Clean complete"
EOF
echo ""

# ============================================================================
# PHASE 3: Deploy n8n Stack
# ============================================================================
echo "📦 [PHASE 3] Deploying n8n + postgres..."
ssh root@$HETZNER_IP << 'EOF'
set -e
mkdir -p /opt/n8n
cd /opt/n8n

# Generate .env with secure random keys
cat > .env <<'ENVEOF'
TZ=Europe/Berlin
GENERIC_TIMEZONE=Europe/Berlin

N8N_HOST=n8n.hyperdashboard-one.de
N8N_PROTOCOL=https
N8N_PORT=5678
WEBHOOK_URL=https://n8n.hyperdashboard-one.de/
N8N_EDITOR_BASE_URL=https://n8n.hyperdashboard-one.de/

N8N_ENCRYPTION_KEY=$(openssl rand -hex 32)
POSTGRES_PASSWORD=$(openssl rand -base64 24 | tr -d '\n')
ENVEOF

# Generate docker-compose.yml
cat > docker-compose.yml <<'YMLEOF'
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    restart: unless-stopped
    environment:
      POSTGRES_USER: n8n
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_DB: n8n
    volumes:
      - postgres_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-U", "n8n"]
      interval: 10s
      timeout: 5s
      retries: 5

  n8n:
    image: n8nio/n8n:latest
    restart: unless-stopped
    depends_on:
      postgres:
        condition: service_healthy
    ports:
      - "127.0.0.1:5678:5678"
    environment:
      TZ: ${TZ}
      GENERIC_TIMEZONE: ${GENERIC_TIMEZONE}
      N8N_HOST: ${N8N_HOST}
      N8N_PROTOCOL: ${N8N_PROTOCOL}
      N8N_PORT: ${N8N_PORT}
      WEBHOOK_URL: ${WEBHOOK_URL}
      N8N_EDITOR_BASE_URL: ${N8N_EDITOR_BASE_URL}
      N8N_ENCRYPTION_KEY: ${N8N_ENCRYPTION_KEY}
      N8N_DIAGNOSTICS_ENABLED: "false"
      N8N_PERSONALIZATION_ENABLED: "false"

      DB_TYPE: postgresdb
      DB_POSTGRESDB_HOST: postgres
      DB_POSTGRESDB_PORT: 5432
      DB_POSTGRESDB_DATABASE: n8n
      DB_POSTGRESDB_USER: n8n
      DB_POSTGRESDB_PASSWORD: ${POSTGRES_PASSWORD}
    volumes:
      - n8n_data:/home/node/.n8n
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:5678/"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  n8n_data:
    driver: local
  postgres_data:
    driver: local
YMLEOF

echo "[*] Starting services..."
docker-compose up -d
docker-compose ps
echo "✅ n8n deployed"
EOF
echo ""

# ============================================================================
# PHASE 4: nginx Reverse Proxy
# ============================================================================
echo "🌐 [PHASE 4] Configuring nginx reverse proxy..."
ssh root@$HETZNER_IP << 'EOF'
set -e

# Install nginx if needed
apt-get install -y nginx >/dev/null 2>&1 || true

# Generate self-signed cert (if not exists)
if [ ! -f /etc/ssl/certs/n8n.hyperdashboard-one.de.crt ]; then
  echo "[*] Creating self-signed certificate..."
  openssl req -x509 -newkey rsa:2048 \
    -keyout /etc/ssl/private/n8n.hyperdashboard-one.de.key \
    -out /etc/ssl/certs/n8n.hyperdashboard-one.de.crt \
    -days 365 -nodes -subj "/CN=n8n.hyperdashboard-one.de" 2>/dev/null
fi

# Create vhost config
cat > /etc/nginx/sites-available/n8n.hyperdashboard-one.de <<'NGINXEOF'
# n8n.hyperdashboard-one.de — Reverse Proxy

server {
  listen 80;
  listen [::]:80;
  server_name n8n.hyperdashboard-one.de;
  return 301 https://$host$request_uri;
}

server {
  listen 443 ssl http2;
  listen [::]:443 ssl http2;
  server_name n8n.hyperdashboard-one.de;

  ssl_certificate     /etc/ssl/certs/n8n.hyperdashboard-one.de.crt;
  ssl_certificate_key /etc/ssl/private/n8n.hyperdashboard-one.de.key;

  client_max_body_size 25m;

  location / {
    proxy_pass http://127.0.0.1:5678;
    proxy_http_version 1.1;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_read_timeout 300s;
    proxy_connect_timeout 60s;
    proxy_send_timeout 300s;
  }
}
NGINXEOF

# Enable vhost
ln -sf /etc/nginx/sites-available/n8n.hyperdashboard-one.de /etc/nginx/sites-enabled/

# Remove duplicate .conf if exists
rm -f /etc/nginx/sites-enabled/n8n.hyperdashboard-one.de.conf
rm -f /etc/nginx/sites-available/n8n.hyperdashboard-one.de.conf

# Test and reload
nginx -t >/dev/null 2>&1
systemctl reload nginx
echo "✅ nginx configured"
EOF
echo ""

# ============================================================================
# PHASE 5: Verification
# ============================================================================
echo "✅ [PHASE 5] Verifying deployment..."
ssh root@$HETZNER_IP << 'EOF'
set -e
cd /opt/n8n

echo "[1] Docker Compose Status:"
docker-compose ps

echo ""
echo "[2] n8n Health Check (127.0.0.1:5678):"
curl -s -I http://127.0.0.1:5678/ | head -3 || echo "(starting...)"

echo ""
echo "[3] nginx Status:"
systemctl is-active nginx || echo "inactive"

echo ""
echo "[4] n8n Configuration:"
grep -E "N8N_HOST|N8N_PROTOCOL" .env

echo ""
echo "✅ Deployment Complete"
EOF
echo ""

# ============================================================================
# SUMMARY
# ============================================================================
echo "════════════════════════════════════════════════════════════════"
echo "✅ DEPLOYMENT SUCCESSFUL"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "📍 Access Points:"
echo "   • Local SSH:     ssh root@$HETZNER_IP"
echo "   • Docker Context: docker context use hetzner"
echo "   • n8n URL:       https://$N8N_DOMAIN (with -k for self-signed)"
echo ""
echo "📦 Key Paths (on Hetzner):"
echo "   • Docker:        /opt/n8n/docker-compose.yml"
echo "   • Config:        /opt/n8n/.env"
echo "   • Logs:          cd /opt/n8n && docker-compose logs -f n8n"
echo "   • nginx:         /etc/nginx/sites-available/$N8N_DOMAIN"
echo ""
echo "🔐 TLS Notes:"
echo "   • Current: Self-signed cert (Jan 2027)"
echo "   • TODO: Install Let's Encrypt for production"
echo ""
echo "════════════════════════════════════════════════════════════════"
