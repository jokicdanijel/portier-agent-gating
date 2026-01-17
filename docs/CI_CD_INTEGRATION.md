# 🚀 Git & CI/CD Integration: Auto-Audit bei Commits

**Vollständige Anleitung: GitHub Actions + Pre-commit Hooks + Team-Workflows**

---

## 📋 Überblick

Dieser Guide zeigt, wie du:
1. **Pre-commit Hooks** für lokales Auditing einrichtest
2. **GitHub Actions** für Auto-Audit bei Push/PR konfigurierst
3. **Approval-Gates** vor dem Merge zu `main` durchsetzt
4. **Team-Workflows** standardisierst

---

## 🎯 Architecture: 3-Layer Security

```
Local Development
├─ Pre-commit Hook
│  ├─ Checks audit status
│  └─ Blocks unsigned code
├─ Git Push
└─ ✅ Code staged

GitHub Remote
├─ GitHub Actions (audit-gate.yml)
│  ├─ Phase 1: Integrity Check
│  ├─ Phase 2: Signature Verification
│  ├─ Phase 3: Approval Status
│  └─ Merge Gate (blocks if failing)
└─ ✅ Code merged to main

Production
├─ Deploy Approval
├─ Audit Artifacts
└─ Compliance Report
```

---

## 🔧 SETUP: Pre-commit Hooks (Local)

### Step 1: Initialize Git Hooks

```bash
# Make hooks directory executable
chmod +x scripts/setup-git-hooks.sh

# Run setup
./scripts/setup-git-hooks.sh
```

**Output:**
```
✅ Pre-commit hook installed and made executable
✅ Configured: Force-push protection on main
✅ Updated .gitignore with audit-safe rules
✅ Setup Complete
```

### Step 2: Verify Pre-commit Hook

```bash
ls -lh .git/hooks/pre-commit
# -rwxr-xr-x ... .git/hooks/pre-commit

# Test it
cat .git/hooks/pre-commit | head -20
```

### Step 3: Make a Test Commit

```bash
# Create a file WITHOUT auditing it
echo "test code" > generated_code/test_file.py
git add generated_code/test_file.py

# Try to commit (should fail!)
git commit -m "Add test file"
```

**Expected Output:**
```
════════════════════════════════════════════════════
Pre-Commit Audit Gate
════════════════════════════════════════════════════

📋 Checking staged changes:
   - generated_code/test_file.py

[✗] NOT AUDITED: generated_code/test_file.py
[⚠] Run: ./scripts/agent_gate.sh audit generated_code/test_file.py <model> <prompt>

────────────────────────────────────────────────────
Verified: 0 | Errors: 1

[✗] COMMIT BLOCKED: Audit gate failed

Fix issues and try again:
  1) Audit missing files
  2) Re-audit modified files
  3) Run: git add <files>
  4) Retry: git commit
```

### Step 4: Fix It

```bash
# Audit the file
./scripts/agent_gate.sh audit generated_code/test_file.py \
  "tinyllama" "Test file demonstration"

# Re-stage
git add generated_code/test_file.py
git add generated_code/.audit/audit_log.jsonl

# Retry commit (should succeed)
git commit -m "Add test file (audited)"
```

**Expected Output:**
```
════════════════════════════════════════════════════
Pre-Commit Audit Gate
════════════════════════════════════════════════════

[✓] generated_code/test_file.py (audited)

────────────────────────────────────────────────────
Verified: 1 | Errors: 0

[✓] All checks passed - commit allowed

[main 1a2b3c4] Add test file (audited)
 2 files changed, 3 insertions(+)
```

---

## 🤖 GitHub Actions: Automated Audit Gate

### What's Included

**File:** `.github/workflows/audit-gate.yml`

**3 Automated Jobs:**

1. **integrity-check** - Phase 1
   - Verifies SHA256 hashes
   - Detects modified files
   - Runs on push/PR

2. **signature-check** - Phase 2
   - Validates GPG signatures
   - Checks .sig files
   - Runs on push/PR

3. **approval-check** - Phase 3
   - Validates approval status
   - Blocks if rejected
   - Blocks if pending (optional)
   - Runs on push/PR

4. **audit-report** - Summary
   - Generates detailed report
   - Uploads artifacts (90 days)
   - Comments on PRs

### How It Works

```yaml
on:
  push:
    branches: [main, develop]
    paths:
      - 'generated_code/**'
  pull_request:
    branches: [main, develop]
    paths:
      - 'generated_code/**'
```

**Trigger:** Nur wenn `generated_code/` geändert wird

**Actions:**
1. Checkout code
2. Verify SHA256 hashes
3. Check GPG signatures
4. Validate approvals
5. Generate report
6. Upload artifacts
7. Comment on PR

### Manual Test

```bash
# Push to develop branch (not main yet!)
git push origin develop

# GitHub Actions wird automatisch ausgelöst
# Check: https://github.com/YOUR_REPO/actions
```

### View Results

```
✅ Your branch has no conflicts with the base branch
✓ All status checks passed

 integrity-check ✅ PASSED (3m 45s)
   - Verified 5 files
   - 0 hash mismatches

 signature-check ✅ PASSED (2m 10s)
   - 3 signatures verified
   - GPG validation OK

 approval-check ✅ PASSED (1m 5s)
   - All files approved
   - No rejections

 audit-report ✅ PASSED
   - Report generated
   - Artifacts uploaded
```

### PR Comment

GitHub Actions added a comment auf deinem PR:

```
## 🔐 Agent-Gating Audit Report

### Phase 1: Integrity ✅
- Audit-Trail: ACTIVE
- Hash Verification: PASSED

### Phase 2: Signatures 🔐
- Digital Signatures: ACTIVE
- Tamper-Detection: ENABLED

### Phase 3: Approval Workflow ✅
- Status: ACTIVE
- Approval Gate: ENFORCED

Result: All security gates passed ✅
```

---

## 📊 WORKFLOW: Step-by-Step Example

### Scenario: Team Member Adds New Feature

**Developer (You):**

```bash
# 1. Create feature
cd /home/danijel-jd/Dokumente/Workspace/Docker_Desktop

# 2. Generate code with Ollama
docker exec ollama-test ollama run deepseek-coder:6.7b \
  "Write Python function for data validation" > generated_code/validator.py

# 3. Audit locally
./scripts/agent_gate.sh audit generated_code/validator.py \
  "deepseek-coder:6.7b" \
  "Write Python function for data validation"

# 4. Stage changes
git add generated_code/validator.py
git add generated_code/.audit/audit_log.jsonl

# 5. Commit (pre-commit hook runs)
git commit -m "Add data validator function"
# ✓ Pre-commit hook: Checks passed

# 6. Push
git push origin feature/validator
```

**GitHub Actions (Automatic):**

```
1. Integrity Check
   ✅ validator.py hash verified
   ✅ No modifications detected

2. Signature Check  
   ℹ️  No signatures (optional)

3. Approval Check
   ⏳ Waiting for approvals

4. PR Comment
   [GitHub bot comments with results]
```

**Code Reviewer (Team Lead):**

```bash
# 1. Clone & checkout PR branch
git fetch origin pull/123/head:review-pr
git checkout review-pr

# 2. Verify locally
./scripts/agent_gate.sh verify
# ✅ Alle Files sind intakt ✓

# 3. Review code
cat generated_code/validator.py
# [Review quality]

# 4. If approved, approve locally
./scripts/agent_gate.sh approve generated_code/validator.py \
  "Code reviewed and approved - meets quality standards"

# 5. Push approval
git add generated_code/.audit/approvals.jsonl
git commit -m "Approve validator.py for production"
git push origin review-pr

# OR directly in GitHub: Click "Approve"
```

**GitHub Actions (After Approval):**

```
3. Approval Check
   ✅ validator.py is approved
   ✅ Merge allowed

Status: All checks passed ✅
Action: Ready to merge
```

**DevOps/Maintainer:**

```bash
# 1. Merge PR
# (In GitHub UI, click "Squash and merge")

# 2. Deploy (only after merge to main)
./deploy.sh
# Only runs if all audit gates passed!
```

---

## 🔐 Merge Protection Rules (GitHub)

### Setup Branch Protection

**GitHub Settings → Branches → Add rule:**

```
Branch name pattern: main

✅ Require a pull request before merging
   ✅ Require approvals
   ✅ Dismiss stale pull request approvals

✅ Require status checks to pass before merging
   ✅ integrity-check
   ✅ signature-check
   ✅ approval-check
   ✅ audit-report

✅ Require up-to-date branches
✅ Require signed commits
✅ Restrict who can push to matching branches
```

**Result:** Cannot merge without:
- ✅ Phase 1: Integrity verified
- ✅ Phase 2: Signatures valid
- ✅ Phase 3: All approved
- ✅ Code review approval

---

## 👥 Team Workflows

### Developer Role

**Daily Workflow:**

```bash
# Before starting
git checkout develop
git pull origin develop

# During work
1) Generate code (Ollama)
2) Audit code (./scripts/agent_gate.sh audit)
3) Stage & commit (pre-commit hook checks)
4) Push to feature branch
5) GitHub Actions verifies automatically

# When ready for review
1) Create PR
2) Request approval from lead
3) Wait for CI/CD to pass
4) Address review feedback
5) Push updates (CI/CD re-runs)
```

### Code Reviewer Role

**Review Process:**

```bash
# When PR is created
1) Wait for GitHub Actions to pass
2) Review code changes
3) If approved:
   ./scripts/agent_gate.sh approve <file> "LGTM"
   git push
4) If issues:
   ./scripts/agent_gate.sh reject <file> "Needs error handling"
   Comment on PR with feedback
5) Developer fixes and pushes again
```

### DevOps/Release Manager Role

**Deployment Approval:**

```bash
# Before deployment
1) Check approval-status
   ./scripts/agent_gate.sh approval-status
   
2) Verify all gates passed
   - Phase 1: ✅ Integrity
   - Phase 2: ✅ Signatures
   - Phase 3: ✅ Approvals
   
3) Merge to main
   (GitHub UI or CLI)
   
4) Deploy
   ./deploy.sh
   
5) Document
   git tag -a v1.2.0 -m "Release 1.2.0 - audited & approved"
   git push origin v1.2.0
```

---

## 📈 Audit Trail & Reporting

### View Complete Audit History

```bash
# Audit-Log (Phase 1)
./scripts/agent_gate.sh list

# Signatures (Phase 2)
./scripts/agent_gate.sh list-sigs

# Approvals (Phase 3)
./scripts/agent_gate.sh approval-status
```

### Generate Compliance Report

```bash
# All files + status
cat generated_code/.audit/inventory.json | jq '.files[]'

# Approval timeline
cat generated_code/.audit/approvals.jsonl | jq '.timestamp, .file, .action'

# Export to CSV
echo "timestamp,file,status,approver" > audit_report.csv
cat generated_code/.audit/approvals.jsonl | jq -r '[.timestamp, .file, .status, .approver] | @csv' >> audit_report.csv
```

### Archive Audit Logs

```bash
# Create backup
tar -czf audit_backup_$(date +%Y%m%d).tar.gz generated_code/.audit/

# For compliance
# Keep indefinitely
# Backup to secure storage

# Verify backup
tar -tzf audit_backup_20260117.tar.gz
```

---

## 🔒 Security Best Practices

### For Developers

```bash
# ✅ DO
./scripts/agent_gate.sh audit <file> <model> <prompt>
git add .
git commit -m "description"  # pre-commit checks

# ❌ DON'T
git add -f --force          # Bypass pre-commit
git push --force            # Force push (blocked by GitHub)
git commit --no-verify      # Skip hooks with -n flag
```

### For Teams

```bash
# ✅ DO
1) Audit all generated code immediately
2) Request approvals for production
3) Review audit logs before deployment
4) Keep GPG keys secure

# ❌ DON'T
1) Commit uaudited code
2) Bypass GitHub protection rules
3) Rewrite git history on main
4) Share GPG keys
```

### For DevOps

```bash
# ✅ DO
1) Keep CI/CD gates enabled
2) Require approvals before merge
3) Monitor audit logs
4) Rotate GPG keys quarterly

# ❌ DON'T
1) Disable status checks
2) Auto-merge all PRs
3) Ignore failed gates
4) Use same GPG key for everyone
```

---

## 🚨 Troubleshooting

### Problem: Pre-commit Hook Not Running

```bash
# Check hook exists
ls -lh .git/hooks/pre-commit

# Make executable
chmod +x .git/hooks/pre-commit

# Test
git commit -m "test"
```

### Problem: GitHub Actions Failing

```bash
# Check logs
# GitHub UI → Actions → Run

# Common issues:
1) Audit-Log missing → Run: ./scripts/agent_gate.sh init
2) Hash mismatch → File modified after audit
3) File not audited → Must audit before commit

# Fix & retry
git push
```

### Problem: Cannot Merge (Status Checks)

```bash
# Check what's failing
# GitHub UI → Pull Request → Checks

# If integrity-check failing:
./scripts/agent_gate.sh verify

# If approval failing:
./scripts/agent_gate.sh approval-status

# If signature failing:
./scripts/agent_gate.sh list-sigs
```

---

## 📚 Commands Reference

### Local (Pre-commit)

```bash
./scripts/setup-git-hooks.sh        # Setup hooks
git commit                            # Runs pre-commit hook
./scripts/agent_gate.sh verify       # Manual verify
```

### Audit

```bash
./scripts/agent_gate.sh init                   # Initialize
./scripts/agent_gate.sh audit <f> <m> <p>    # Register
./scripts/agent_gate.sh sign <f>              # Sign (Phase 2)
./scripts/agent_gate.sh request-approval <f> # Request approval
./scripts/agent_gate.sh approve <f> <comment> # Grant approval
./scripts/agent_gate.sh approval-status       # Check status
```

### Git

```bash
git push origin feature-branch       # Triggers GitHub Actions
git pull origin main                 # Get approved changes
git log --oneline --all              # View history
git tag -a v1.0.0 -m "Release"      # Tag release
```

---

## 🎯 Implementation Checklist

- [ ] Run `./scripts/setup-git-hooks.sh`
- [ ] Verify pre-commit hook works
- [ ] Make test commit
- [ ] Push to feature branch
- [ ] Watch GitHub Actions run
- [ ] Review audit report
- [ ] Check PR comment from bot
- [ ] Request review from team
- [ ] Review and approve
- [ ] Merge to main
- [ ] Verify deployment

---

## 📖 Related Documentation

- [SECURITY_PHASES.md](./SECURITY_PHASES.md) - Security model
- [agent_gate.sh](../scripts/agent_gate.sh) - Implementation
- [audit-gate.yml](../.github/workflows/audit-gate.yml) - GitHub Actions

---

**✅ Fertig! Dein Team hat jetzt automatisiertes Auditing bei jedem Commit.**
