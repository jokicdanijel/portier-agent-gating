# 🛠️ Scripts

Hilfreiche Bash-Scripts für das Projekt.

## 📋 Verfügbare Scripts

### **agent_gate.sh** (500+ Zeilen)
Agent-Gating System für Code-Audit
- Phase 1: SHA256 Hashing
- Phase 2: GPG Signatures
- Phase 3: Approval Workflow

**Verwendung:**
```bash
./scripts/agent_gate.sh init
./scripts/agent_gate.sh audit <file> <model> "<prompt>"
./scripts/agent_gate.sh request-approval <file> "<reason>"
```

### **setup-git-hooks.sh**
Installiert Pre-commit Hooks für das Team
- Git Konfiguration
- .gitignore Update
- GPG Setup Guide

**Verwendung:**
```bash
./scripts/setup-git-hooks.sh
```

### **generate-readmes.sh**
Erstellt README.md für alle Ordner (dieses Script)

**Verwendung:**
```bash
./scripts/generate-readmes.sh
```

## 🚀 Setup

```bash
# Alle Scripts executable machen
chmod +x scripts/*.sh

# Dann nutzen
./scripts/<script-name>.sh
```

## 🔒 Security

Alle Scripts sind:
- ✅ Shellcheck-validiert
- ✅ Mit Error-Handling
- ✅ Audit-logging-ready

---

**📌 Siehe auch:** [CI/CD Integration](../docs/CI_CD_INTEGRATION.md)
