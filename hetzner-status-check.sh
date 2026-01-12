#!/bin/bash
# ============================================================================
# hetzner-status-check.sh
# Quick Status Check für n8n + nginx auf Hetzner
# ============================================================================
set -euo pipefail

HETZNER_IP="${HETZNER_IP:-77.42.23.168}"

echo "════════════════════════════════════════════════════════════════"
echo "📊 HETZNER n8n STATUS CHECK"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Check 1: SSH Connection
echo "1️⃣  SSH Connection:"
if ssh -o ConnectTimeout=3 root@$HETZNER_IP "echo OK" >/dev/null 2>&1; then
  echo "   ✅ SSH OK"
else
  echo "   ❌ SSH FAILED"
  exit 1
fi
echo ""

# Check 2: Docker Status
echo "2️⃣  Docker Containers:"
ssh root@$HETZNER_IP "cd /opt/n8n && docker-compose ps" | tail -3
echo ""

# Check 3: Port Status
echo "3️⃣  Port Status (80, 443):"
ssh root@$HETZNER_IP "netstat -tulnp 2>/dev/null | grep -E ':80|:443' | awk '{print \"   \" \$0}' || echo '   No results'"
echo ""

# Check 4: n8n Health
echo "4️⃣  n8n Health (127.0.0.1:5678):"
HTTP_CODE=$(ssh root@$HETZNER_IP "curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:5678/" 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
  echo "   ✅ HTTP 200 OK"
elif [ "$HTTP_CODE" = "000" ]; then
  echo "   ⏳ Not ready yet"
else
  echo "   ⚠️  HTTP $HTTP_CODE"
fi
echo ""

# Check 5: nginx Status
echo "5️⃣  nginx Status:"
nginx_status=$(ssh root@$HETZNER_IP "systemctl is-active nginx" 2>/dev/null || echo "error")
if [ "$nginx_status" = "active" ]; then
  echo "   ✅ Active"
else
  echo "   ❌ $nginx_status"
fi
echo ""

# Check 6: TLS Certificate
echo "6️⃣  TLS Certificate Info:"
ssh root@$HETZNER_IP "openssl x509 -in /etc/ssl/certs/n8n.hyperdashboard-one.de.crt -noout -dates 2>/dev/null | sed 's/^/   /'" || echo "   (not found)"
echo ""

# Check 7: Disk Usage
echo "7️⃣  Disk Usage:"
ssh root@$HETZNER_IP "df -h / | tail -1 | awk '{print \"   \" \$5 \" (\" \$3 \"/\" \$2 \")\"}'"
echo ""

echo "════════════════════════════════════════════════════════════════"
echo "✅ Status check complete"
echo "════════════════════════════════════════════════════════════════"
