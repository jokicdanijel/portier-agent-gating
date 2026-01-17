#!/bin/bash

# ============================================================================
# generate-readmes.sh
# Erstellt README.md für alle Ordner im Verzeichnis
# ============================================================================

set -e

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

echo "════════════════════════════════════════════════════════════"
echo "📚 README.md Generator für alle Ordner"
echo "════════════════════════════════════════════════════════════"
echo

# Funktion: README für Ordner erstellen
create_readme() {
    local dir="$1"
    local readme="$dir/README.md"
    
    if [[ -f "$readme" ]]; then
        echo "⏭️  $dir: README.md existiert bereits"
        return
    fi
    
    echo "📝 Erstelle README.md für: $dir"
    
    # Zähle Dateien im Ordner
    local file_count=$(find "$dir" -type f | wc -l)
    local dir_count=$(find "$dir" -type d | wc -l)
    
    # Erstelle Inhalt basierend auf Ordnername
    case "$dir" in
        "docs")
            cat > "$readme" << 'EOF'
# 📚 Documentation

Diese Ordner enthält die Projektdokumentation.

## 📖 Inhalte

- **CI_CD_INTEGRATION.md** - Git & CI/CD Integration Guide (Phase C)
- **N8N_VHOST_RUNBOOK.md** - n8n Subdomain Routing (optional)
- Weitere Dokumentation und Guides

## 🎯 Wie nutzen?

```bash
# Alle Docs anschauen
ls -lh docs/

# Spezifisches Doc lesen
cat docs/CI_CD_INTEGRATION.md
```

## 🔍 Struktur

```
docs/
├── CI_CD_INTEGRATION.md    (653 Zeilen)
├── N8N_VHOST_RUNBOOK.md    (optional)
└── README.md               (dieses File)
```

---

**📌 Siehe auch:** [Hauptprojekt README](../README.md)
EOF
            ;;
        "scripts")
            cat > "$readme" << 'EOF'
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
EOF
            ;;
        "generated_code")
            cat > "$readme" << 'EOF'
# 🤖 Generated Code

Automatisch generierter Code von Ollama Models.

## 📦 Was ist hier?

- Code generiert von **tinyllama** (schnell, leicht)
- Code generiert von **deepseek-coder:6.7b** (komplex, intelligent)
- Alle Dateien sind auditiert via `agent_gate.sh`

## 🔍 Audit-Status

Jede Datei wird gecheckt:
- ✅ SHA256 Hashing (Integrität)
- ✅ GPG Signatures (Authentizität)
- ✅ Approval Gate (vor merge)

**Audit-Trail:** [audit_log.jsonl](../.audit/audit_log.jsonl)

## 🚀 Neue Code generieren

```bash
# Terminal 1: Container starten
./test-vm.sh up

# Terminal 2: Code mit Ollama generieren
docker exec ollama-test ollama run tinyllama "Schreibe Python Code für..."

# Terminal 3: Code auditieren
./scripts/agent_gate.sh audit generated_code/myfile.py tinyllama "..."

# Dann committen
git add generated_code/myfile.py
git commit -m "Add generated code"
```

## 📊 Struktur

```
generated_code/
├── .audit/
│   ├── audit_log.jsonl
│   ├── inventory.json
│   └── approvals.jsonl
├── *.py          (Python Code)
├── *.md          (Dokumentation)
└── README.md     (dieses File)
```

---

**📌 Siehe auch:** [Agent-Gating System](../scripts/agent_gate.sh)
EOF
            ;;
        ".github")
            cat > "$readme" << 'EOF'
# 🐙 GitHub Configuration

GitHub-spezifische Konfiguration und Workflows.

## 📁 Inhalte

### **workflows/**
GitHub Actions Workflows

- **audit-gate.yml** (309 Zeilen)
  - Läuft auf: push zu main/develop, pull_request
  - 4 Jobs: integrity-check, signature-check, approval-check, audit-report
  - Blockt Merge wenn Audit fehlschlägt

## 🚀 Was passiert automatisch?

```mermaid
Developer Push
    ↓
GitHub Actions startet
    ├─ Job 1: Integrity Check (SHA256)
    ├─ Job 2: Signature Check (GPG)
    ├─ Job 3: Approval Check (Status)
    └─ Job 4: Audit Report (Artifacts)
        ↓
PR-Comment mit Ergebnissen
        ↓
Merge erlaubt wenn ✅ alle Checks passed
```

## 🔧 Konfiguration

```bash
# Status Checks erforderlich
Settings → Branches → main
→ Require status checks (integrity, signature, approval)

# Force Push verhindern
core.hooksPath = .git/hooks
receive.denyForcePushes = true
```

---

**📌 Siehe auch:** [CI/CD Integration](../docs/CI_CD_INTEGRATION.md)
EOF
            ;;
        *)
            # Standard README für unbekannte Ordner
            cat > "$readme" << EOF
# 📁 $dir

Ordner für das Projekt.

## 📊 Inhalt

Dateien: $file_count
Unterordner: $((dir_count - 1))

\`\`\`bash
ls -lh $dir/
\`\`\`

## 🎯 Zweck

[Beschreibung des Ordnerzwecks hinzufügen]

---

**📌 Generiert:** $(date)
EOF
            ;;
    esac
    
    echo "✅ README.md erstellt: $readme"
}

# Gehe durch alle Ordner
for dir in */; do
    dir="${dir%/}"  # Entferne trailing slash
    [[ "$dir" != ".git" && "$dir" != ".github" && "$dir" != "node_modules" && "$dir" != ".venv" ]] && \
        create_readme "$dir"
done

# Auch .github Ordner
[[ -d ".github" ]] && create_readme ".github"

echo
echo "════════════════════════════════════════════════════════════"
echo "✅ README.md Generation abgeschlossen!"
echo "════════════════════════════════════════════════════════════"
echo

# Git Status anzeigen
echo "📊 Git Status:"
git status --short | grep "README.md" || echo "Keine neuen README.md Dateien"
echo

# Optionen
echo "🚀 Nächste Schritte:"
echo "1. Gründlich lesen und ggf. anpassen:"
echo "   cat docs/README.md"
echo
echo "2. Git commit:"
echo "   git add */README.md .github/README.md"
echo "   git commit -m 'Add README.md files to all directories'"
echo
echo "3. Git push:"
echo "   git push origin main"
