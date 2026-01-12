# n8n auf Hetzner — Operations Runbook

## 🚀 Quick Start

```bash
# 1. Deployment ausführen
bash hetzner-n8n-deploy.sh

# 2. Docker Context Setup
bash docker-context-setup.sh

# 3. Status prüfen
bash hetzner-status-check.sh
```

---

## 📍 Access Points

### Lokal (von deinem Rechner)
```bash
# SSH zur Box
ssh root@77.42.23.168

# Docker Commands über SSH Context
docker context use hetzner
docker ps
docker-compose -f /opt/n8n/docker-compose.yml logs -f n8n
docker context use default  # zurück zu lokal
```

### Remote (auf Hetzner)
```bash
# SSH Session öffnen
ssh root@77.42.23.168

# Im Server dann:
cd /opt/n8n
docker-compose ps
docker-compose logs -f n8n
docker-compose restart
docker-compose down
```

---

## 📊 Key Files on Hetzner

| Path | Beschreibung |
|------|-------------|
| `/opt/n8n/.env` | n8n + postgres Secrets |
| `/opt/n8n/docker-compose.yml` | Docker Compose Stack |
| `/opt/n8n/` | n8n Data (volumes) |
| `/etc/nginx/sites-available/n8n.hyperdashboard-one.de` | nginx vhost Config |
| `/etc/ssl/certs/n8n.hyperdashboard-one.de.crt` | TLS Certificate |

---

## 🔧 Häufige Tasks

### Logs anschauen
```bash
# Lokal (Docker Context)
docker context use hetzner
docker-compose -f /opt/n8n/docker-compose.yml logs -f n8n

# Oder per SSH
ssh root@77.42.23.168 "cd /opt/n8n && docker-compose logs -f n8n"
```

### Services neu starten
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose restart
EOF
```

### nginx testen
```bash
ssh root@77.42.23.168 "nginx -t && echo OK"
```

### Disk Usage
```bash
ssh root@77.42.23.168 "df -h /"
```

---

## 🔐 TLS / Let's Encrypt Setup

### Aktuelller Status
- **Cert**: Self-signed
- **Valid until**: Jan 12, 2027
- **Type**: For testing only

### Production (Let's Encrypt)
```bash
ssh root@77.42.23.168 << 'EOF'
apt-get install -y certbot python3-certbot-nginx
certbot certonly --standalone -d n8n.hyperdashboard-one.de
# Then update nginx.conf paths and reload
EOF
```

---

## 🐳 Docker Compose Commands (via SSH Context)

```bash
docker context use hetzner

# Status
docker ps
docker-compose -f /opt/n8n/docker-compose.yml ps

# Logs
docker-compose -f /opt/n8n/docker-compose.yml logs -f
docker-compose -f /opt/n8n/docker-compose.yml logs -f n8n

# Restart
docker-compose -f /opt/n8n/docker-compose.yml restart

# Stop
docker-compose -f /opt/n8n/docker-compose.yml down

# Start
docker-compose -f /opt/n8n/docker-compose.yml up -d

# Cleanup (volumes)
docker-compose -f /opt/n8n/docker-compose.yml down -v
```

---

## 🚨 Troubleshooting

### Port 5678 already in use
```bash
ssh root@77.42.23.168 "lsof -i :5678 || echo 'Port free'"
```

### Certificate Error
```bash
ssh root@77.42.23.168 "openssl x509 -in /etc/ssl/certs/n8n.hyperdashboard-one.de.crt -text -noout | head -20"
```

### nginx Error
```bash
ssh root@77.42.23.168 "nginx -T"  # Full config dump
```

### n8n won't start
```bash
docker context use hetzner
docker logs n8n_n8n_1  # Read full logs
docker inspect n8n_n8n_1  # Inspect container
```

---

## 📝 Environment Variables (n8n)

Location: `/opt/n8n/.env`

Key variables:
- `N8N_HOST`: Domain for webhooks (n8n.hyperdashboard-one.de)
- `N8N_PROTOCOL`: https (wichtig für Webhooks!)
- `N8N_ENCRYPTION_KEY`: Generated on deploy
- `POSTGRES_PASSWORD`: Generated on deploy

---

## 🔄 Backup & Restore

### Backup n8n data
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose exec n8n n8n export:workflow --backup > n8n_backup_$(date +%Y%m%d).json
EOF
```

### Restore
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose exec -T n8n n8n import:workflow --input n8n_backup_20260112.json
EOF
```

---

## 📞 Support / Debug

```bash
# All at once
bash hetzner-status-check.sh

# Detailed info
ssh root@77.42.23.168 << 'EOF'
echo "=== SYSTEM INFO ==="
uname -a
echo ""
echo "=== DOCKER ==="
docker --version
docker ps -a
echo ""
echo "=== DISK ==="
df -h /
echo ""
echo "=== MEMORY ==="
free -h
EOF
```
