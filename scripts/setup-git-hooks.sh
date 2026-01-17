#!/bin/bash
# ============================================================================
# scripts/setup-git-hooks.sh
# Team onboarding: Install and configure Git hooks for audit gate
# ============================================================================

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
HOOKS_DIR="${ROOT}/.git/hooks"

echo "╔════════════════════════════════════════════════════╗"
echo "║  Git Hooks Setup for Agent-Gating System           ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

# Verify git repo
if [[ ! -d "${ROOT}/.git" ]]; then
    echo "❌ Not a git repository: ${ROOT}"
    exit 1
fi

echo "📁 Git directory: ${ROOT}/.git"
echo ""

# ============================================================
# Pre-commit Hook
# ============================================================
echo "📝 Installing pre-commit hook..."

PRE_COMMIT_HOOK="${HOOKS_DIR}/pre-commit"

if [[ ! -f "${PRE_COMMIT_HOOK}" ]]; then
    echo "❌ Pre-commit hook not found"
    exit 1
fi

chmod +x "${PRE_COMMIT_HOOK}"
echo "✅ Pre-commit hook installed and made executable"
echo "   Location: ${PRE_COMMIT_HOOK}"
echo ""

# ============================================================
# Git Configuration
# ============================================================
echo "⚙️  Configuring Git..."

# Prevent accidental force pushes to main
git config --local receive.denyForcePushes true 2>/dev/null || true
echo "✅ Configured: Force-push protection on main"

# Set pre-commit hook as required
git config --local core.hooksPath .git/hooks 2>/dev/null || true
echo "✅ Configured: Git hooks path"

echo ""

# ============================================================
# GPG Setup (Optional)
# ============================================================
echo "🔐 GPG Configuration (Optional)"
echo ""

echo "To sign commits with GPG:"
echo "  1) Generate or import GPG key:"
echo "     gpg --full-generate-key"
echo ""
echo "  2) List available keys:"
echo "     gpg --list-secret-keys --keyid-format LONG"
echo ""
echo "  3) Configure Git:"
echo "     git config --global user.signingkey <key-id>"
echo "     git config --global commit.gpgSign true"
echo ""
echo "  4) For this repo only:"
echo "     git config --local user.signingkey <key-id>"
echo "     git config --local commit.gpgSign true"
echo ""

# ============================================================
# .gitignore for Audit Artifacts
# ============================================================
echo "📋 Updating .gitignore..."

GITIGNORE="${ROOT}/.gitignore"

if [[ ! -f "${GITIGNORE}" ]]; then
    touch "${GITIGNORE}"
fi

# Check if audit entries exist
if ! grep -q "# Agent-Gating System" "${GITIGNORE}" 2>/dev/null; then
    cat >> "${GITIGNORE}" << 'GITIGNORE_CONTENT'

# ============================================================
# Agent-Gating System
# ============================================================

# Keep audit logs and signatures in repo (needed for compliance)
# generated_code/.audit/ is intentionally NOT ignored

# But ignore these:
*.sig.tmp
.audit.lock
GITIGNORE_CONTENT
    echo "✅ Updated .gitignore with audit-safe rules"
else
    echo "⚠️  .gitignore already configured"
fi

echo ""

# ============================================================
# Pre-push Hook (Optional Advanced)
# ============================================================
echo "🚀 Optional: Pre-push Hook"
echo ""
echo "To add pre-push verification, create:"
echo "  .git/hooks/pre-push"
echo ""
echo "This would:"
echo "  - Verify all signatures before push"
echo "  - Check approval status"
echo "  - Prevent unapproved code from reaching main"
echo ""

# ============================================================
# Summary
# ============================================================
echo ""
echo "╔════════════════════════════════════════════════════╗"
echo "║  ✅ Setup Complete                                 ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""
echo "🎯 Next Steps:"
echo "  1) Make your changes"
echo "  2) Audit files: ./scripts/agent_gate.sh audit <file> <model> <prompt>"
echo "  3) Stage changes: git add ."
echo "  4) Commit (pre-commit hook runs automatically):"
echo "     git commit -m 'Add feature X'"
echo ""
echo "  5) If committing fails:"
echo "     - Check what files failed audit"
echo "     - Run: ./scripts/agent_gate.sh audit <file> <model> <prompt>"
echo "     - Re-stage and retry"
echo ""
echo "📖 Documentation: generated_code/SECURITY_PHASES.md"
echo ""
