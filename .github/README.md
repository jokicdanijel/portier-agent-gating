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
