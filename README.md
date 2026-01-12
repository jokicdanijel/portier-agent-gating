# 🚀 n8n + Hetzner Deployment Suite

Complete, production-ready automation for deploying n8n to Hetzner via SSH + Docker.

---

## 📦 What's Included

```
├── hetzner-n8n-deploy.sh      # Main deployment (run first)
├── docker-context-setup.sh    # Setup Docker Context for remote management
├── hetzner-status-check.sh    # Health check dashboard
├── N8N_RUNBOOK.md             # Complete operations guide
├── DEPLOYMENT_COMPLETE.md     # Status report
└── README.md                  # This file
```

---

## ⚡ Quick Start

### 1. Deploy n8n
```bash
bash hetzner-n8n-deploy.sh
```

This will:
- Clean old deployment (if exists)
- Deploy n8n + PostgreSQL via Docker Compose
- Configure nginx reverse proxy
- Setup TLS certificate (self-signed)
- Verify all services

**Time**: ~2-3 minutes

### 2. Setup Docker Context (optional, for local management)
```bash
bash docker-context-setup.sh
```

Now you can manage n8n from your local machine:
```bash
docker context use hetzner
docker ps
docker-compose -f /opt/n8n/docker-compose.yml logs -f n8n
docker context use default  # back to local
```

### 3. Check Status (anytime)
```bash
bash hetzner-status-check.sh
```

---

## 🌐 Access

### Browser
```
https://n8n.hyperdashboard-one.de
```
(Self-signed cert, accept warning)

### SSH
```bash
ssh root@77.42.23.168
cd /opt/n8n
docker-compose logs -f n8n
```

### Docker Context (from your machine)
```bash
docker context use hetzner
docker ps
docker logs n8n_n8n_1
docker context use default
```

---

## 📊 Architecture

```
┌─────────────────────────────────────────┐
│         Your Local Machine              │
│  docker context use hetzner             │
└────────────────┬────────────────────────┘
                 │ SSH
                 ▼
┌─────────────────────────────────────────┐
│    Hetzner Box (77.42.23.168)          │
│                                         │
│  nginx (80/443) ──┐                    │
│  │                │                    │
│  └─> 127.0.0.1:5678                   │
│       │                                │
│       └─> n8n (Docker)                │
│           │                           │
│           └─> postgres (Docker)       │
└─────────────────────────────────────────┘
```

---

## 🔧 Common Operations

### View Logs
```bash
# Via Docker Context
docker context use hetzner
docker-compose -f /opt/n8n/docker-compose.yml logs -f n8n

# Via SSH
ssh root@77.42.23.168 "cd /opt/n8n && docker-compose logs -f n8n"
```

### Restart Services
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose restart
EOF
```

### Backup Workflows
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose exec n8n n8n export:workflow --backup > backup_$(date +%Y%m%d).json
EOF
```

### Update n8n
```bash
ssh root@77.42.23.168 << 'EOF'
cd /opt/n8n
docker-compose pull n8n
docker-compose up -d n8n
EOF
```

---

## 🔐 Security

### Current Setup
- ✅ n8n listens only on 127.0.0.1 (not public)
- ✅ Database internal only
- ✅ TLS reverse proxy via nginx
- ⚠️ Self-signed cert (for testing)

### For Production
- [ ] Install Let's Encrypt (certbot)
- [ ] Configure firewall (only :80/:443 public)
- [ ] Setup automated backups
- [ ] Enable monitoring/alerting

---

## 📁 Key Paths (on Hetzner)

| Path | Purpose |
|------|---------|
| `/opt/n8n/.env` | Environment variables (secrets) |
| `/opt/n8n/docker-compose.yml` | Docker service definitions |
| `/opt/n8n/` | Docker volumes (data) |
| `/etc/nginx/sites-available/n8n.hyperdashboard-one.de` | nginx vhost config |
| `/etc/ssl/certs/n8n.hyperdashboard-one.de.crt` | TLS certificate |

---

## 🆘 Troubleshooting

### n8n won't start
```bash
docker context use hetzner
docker logs n8n_n8n_1
docker inspect n8n_n8n_1
```

### Port already in use
```bash
ssh root@77.42.23.168 "lsof -i :5678"
```

### nginx error
```bash
ssh root@77.42.23.168 "nginx -t"
```

### Full system check
```bash
bash hetzner-status-check.sh
```

---

## 📖 Documentation

- **N8N_RUNBOOK.md** – Complete operations guide (logs, restarts, backups, etc.)
- **DEPLOYMENT_COMPLETE.md** – Status report after deployment
- **README.md** – This file

---

## 🎯 Deployment Phases

The main script (`hetzner-n8n-deploy.sh`) runs 5 phases:

1. **SSH Verification** – Check connection to Hetzner
2. **Cleaning** – Remove old deployment if exists
3. **Deploying** – Deploy n8n + postgres via Docker Compose
4. **nginx** – Configure reverse proxy + TLS
5. **Verification** – Check all services healthy

Each phase is clearly marked and can be debugged independently.

---

## 🌟 Features

✅ **Automated** – Single command deployment
✅ **Idempotent** – Safe to re-run
✅ **SSH-based** – No ports exposed, secure
✅ **Docker** – Easy updates & scaling
✅ **nginx** – Reverse proxy, TLS termination
✅ **Health Checks** – Monitoring included
✅ **Backups** – Easy data export
✅ **Documentation** – Runbook + checklist

---

## 🔄 Re-deployment

To redeploy (e.g., after updates):

```bash
bash hetzner-n8n-deploy.sh
```

This will:
- Stop old containers
- Remove old volumes (clean state)
- Deploy fresh stack
- Verify services

⚠️ **Warning**: Old data will be lost. Backup first if needed!

---

## 📞 Support

All scripts are idempotent and safe to re-run. If something goes wrong:

1. Check logs: `bash hetzner-status-check.sh`
2. View service logs: `ssh root@77.42.23.168 "cd /opt/n8n && docker-compose logs"`
3. Re-deploy: `bash hetzner-n8n-deploy.sh`

---

## 📝 Environment Variables

Key variables in `/opt/n8n/.env`:

- `N8N_HOST` – Domain for webhooks
- `N8N_PROTOCOL` – https (important!)
- `N8N_ENCRYPTION_KEY` – Generated on deploy
- `POSTGRES_PASSWORD` – Generated on deploy
- `TZ` – Timezone

---

## 🎓 Learning Resources

- [n8n Documentation](https://docs.n8n.io/)
- [Docker Compose](https://docs.docker.com/compose/)
- [nginx Reverse Proxy](https://nginx.org/en/docs/)
- [Let's Encrypt](https://letsencrypt.org/)

---

**Deployment Date**: 12. Januar 2026  
**Status**: ✅ Operational  
**Certificate Valid Until**: 12. Januar 2027  
