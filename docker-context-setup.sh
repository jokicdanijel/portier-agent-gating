#!/bin/bash
# ============================================================================
# docker-context-setup.sh
# Setup Docker Context für Hetzner (SSH-basiert)
# ============================================================================
set -euo pipefail

HETZNER_IP="${HETZNER_IP:-77.42.23.168}"
CONTEXT_NAME="hetzner"

echo "════════════════════════════════════════════════════════════════"
echo "🐳 DOCKER CONTEXT SETUP"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Check if context exists
if docker context list | grep -q "^${CONTEXT_NAME} "; then
  echo "✅ Context '${CONTEXT_NAME}' bereits vorhanden"
  docker context use $CONTEXT_NAME
else
  echo "📋 Erstelle Docker Context für $HETZNER_IP..."
  docker context create $CONTEXT_NAME --docker "host=ssh://root@$HETZNER_IP" || true
  docker context use $CONTEXT_NAME
  echo "✅ Context erstellt und aktiviert"
fi

echo ""
echo "📊 Testing Docker PS (Hetzner)..."
docker ps | head -5
echo ""

echo "✅ Setup complete!"
echo ""
echo "Use:"
echo "  docker context use hetzner       # Switch to Hetzner"
echo "  docker ps                        # List containers"
echo "  docker context use default       # Switch back to local"
echo ""
