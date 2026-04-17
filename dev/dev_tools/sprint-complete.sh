#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# SPRINT COMPLETION — Generic Session Wrap-Up
# ═══════════════════════════════════════════════════════════════
#
# Guides through session completion: checks, git summary, commit prep.
# Auto-detects stack via check.sh.
#
# Usage:
#   ./dev/dev_tools/sprint-complete.sh              # Full workflow
#   ./dev/dev_tools/sprint-complete.sh --skip-checks # Skip quality checks
# ═══════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

SKIP_CHECKS=false

for arg in "$@"; do
    case $arg in
        --skip-checks) SKIP_CHECKS=true ;;
    esac
done

echo "═══════════════════════════════════════════════════════════════"
echo "                    🏁 SESSION COMPLETION                      "
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Step 1: Run checks
if [ "$SKIP_CHECKS" = false ]; then
    echo "📋 Step 1: Running quality checks..."
    echo "─────────────────────────────────────────"
    "$SCRIPT_DIR/check.sh" all
    echo ""
fi

# Step 2: Documentation reminders
echo "📝 Step 2: Documentation housekeeping"
echo "─────────────────────────────────────────────"
echo ""

echo "  📖 Project Overview (project-overview.md):"
if [ -f "project-overview.md" ]; then
    SESSION_COUNT=$(grep -c "^### Session " project-overview.md 2>/dev/null || echo "0")
    echo "     Sessions logged: $SESSION_COUNT"
else
    echo "     ⚠️  Project overview not found — create project-overview.md"
fi
echo ""

echo "  🔍 Perplexity Index (dev/perplexity/INDEX.md):"
if [ -f "dev/perplexity/INDEX.md" ]; then
    RESEARCH_COUNT=$(ls -d dev/perplexity/[0-9]* 2>/dev/null | wc -l | tr -d ' ')
    echo "     Research batches: $RESEARCH_COUNT"
else
    echo "     (no research index)"
fi
echo ""

echo "  🔄 Cross-Repo References (dev/references/ecosystem.md):"
if [ -f "dev/references/ecosystem.md" ]; then
    echo "     ✅ Ecosystem file exists"
    OUTBOUND=$(ls dev/references/sync/outbound/*.md 2>/dev/null | grep -v SYNC_TEMPLATE | wc -l | tr -d ' ')
    INBOUND=$(ls dev/references/sync/inbound/*.md 2>/dev/null | wc -l | tr -d ' ')
    echo "     Outbound syncs: $OUTBOUND | Inbound syncs: $INBOUND"
else
    echo "     (no ecosystem file)"
fi
echo ""

echo "  📋 Checklist — ensure these are updated before commit:"
echo "     [ ] project-overview.md — current state and session log updated"
echo "     [ ] dev/perplexity/INDEX.md — research findings indexed (if applicable)"
echo "     [ ] .github/AGENT_OVERVIEW.md — architecture changes (if applicable)"
echo "     [ ] dev/references/ecosystem.md — cross-repo changes (if applicable)"
echo "     [ ] README.md — setup/usage changes (if applicable)"
echo "     [ ] CHANGELOG.md — user-facing changes (if applicable)"
echo "     [ ] communication_layer.md — cleared"
echo "     [ ] dev/temp/ — scratch files removed"
echo ""

# Step 3: Show git changes
echo "📊 Step 3: Summary of changes"
echo "─────────────────────────────────────────────"

if ! git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    echo "❌ Not a git repository"
    exit 1
fi

echo ""
echo "📈 Change statistics:"
git diff --stat HEAD 2>/dev/null || git diff --stat 2>/dev/null || echo "No changes detected"

echo ""
echo "📁 Files changed:"
git diff --name-only HEAD 2>/dev/null | head -30 || git diff --name-only 2>/dev/null | head -30 || echo "No changes detected"

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Step 4: Suggest commit
echo "📝 Step 4: Commit preparation"
echo "─────────────────────────────────────────────"
echo ""
echo "Suggested commit message structure:"
echo "────────────────────────────────────"
echo "<type>: <concise summary>"
echo ""
echo "Changes:"

git diff --name-only HEAD 2>/dev/null | while read file; do
    case "$file" in
        src/*|lib/*|app/*) echo "  - Modified: $file" ;;
        test*|*test*|*spec*) echo "  - Tests: $file" ;;
        *.md) echo "  - Docs: $(basename "$file")" ;;
        *.json|*.yml|*.yaml|*.toml) echo "  - Config: $(basename "$file")" ;;
        *) echo "  - Changed: $file" ;;
    esac
done | sort -u | head -20

echo "────────────────────────────────────"
echo ""
echo "📋 To commit:"
echo "   git add -A && git commit -m 'type: summary'"
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "                    🎉 Ready to commit!                        "
echo "═══════════════════════════════════════════════════════════════"
