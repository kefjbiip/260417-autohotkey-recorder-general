#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# VERSION BUMP — Generic Version Management
# ═══════════════════════════════════════════════════════════════
#
# Bumps version across common project config files.
# Auto-detects version source: package.json, Cargo.toml, pyproject.toml, etc.
#
# Usage:
#   ./dev/dev_tools/version-bump.sh                # Interactive
#   ./dev/dev_tools/version-bump.sh bugfix         # 0.1.2 → 0.1.3
#   ./dev/dev_tools/version-bump.sh minor          # 0.1.2 → 0.2.0
#   ./dev/dev_tools/version-bump.sh major          # 0.1.2 → 1.0.0
#   ./dev/dev_tools/version-bump.sh 2.0.0          # Set specific version
# ═══════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

# ─── Detect Current Version ───────────────────────────────────

CURRENT_VERSION=""
VERSION_SOURCE=""

if [ -f "package.json" ]; then
    CURRENT_VERSION=$(node -p "require('./package.json').version" 2>/dev/null || echo "")
    VERSION_SOURCE="package.json"
elif [ -f "Cargo.toml" ]; then
    CURRENT_VERSION=$(grep -m1 '^version' Cargo.toml | sed 's/.*"\(.*\)".*/\1/')
    VERSION_SOURCE="Cargo.toml"
elif [ -f "pyproject.toml" ]; then
    CURRENT_VERSION=$(grep -m1 '^version' pyproject.toml | sed 's/.*"\(.*\)".*/\1/')
    VERSION_SOURCE="pyproject.toml"
elif [ -f "version.json" ]; then
    CURRENT_VERSION=$(node -p "require('./version.json').version" 2>/dev/null || echo "")
    VERSION_SOURCE="version.json"
elif [ -f "VERSION" ]; then
    CURRENT_VERSION=$(cat VERSION | tr -d '[:space:]')
    VERSION_SOURCE="VERSION"
fi

if [ -z "$CURRENT_VERSION" ]; then
    echo "⚠️  Could not detect current version. No package.json, Cargo.toml, pyproject.toml, etc."
    echo "   Create a VERSION file with your version number (e.g., 0.1.0)"
    exit 1
fi

echo "📦 Current version: $CURRENT_VERSION (from $VERSION_SOURCE)"

# Parse semver
IFS='.' read -r MAJOR MINOR PATCH <<< "${CURRENT_VERSION%-*}"
PATCH="${PATCH%%[^0-9]*}"  # Strip pre-release suffix

calculate_new_version() {
    local bump_type="$1"
    case "$bump_type" in
        bugfix|patch) echo "$MAJOR.$MINOR.$((PATCH + 1))" ;;
        minor)        echo "$MAJOR.$((MINOR + 1)).0" ;;
        major)        echo "$((MAJOR + 1)).0.0" ;;
        *)            echo "$bump_type" ;;  # Assume specific version
    esac
}

# ─── Get Bump Type ─────────────────────────────────────────────

if [ -n "$1" ]; then
    BUMP_TYPE="$1"
else
    echo ""
    echo "Version bump options:"
    echo "  1) bugfix  - $CURRENT_VERSION → $(calculate_new_version bugfix)"
    echo "  2) minor   - $CURRENT_VERSION → $(calculate_new_version minor)"
    echo "  3) major   - $CURRENT_VERSION → $(calculate_new_version major)"
    echo "  4) custom  - Enter specific version"
    echo ""
    printf "Select option (1-4 or enter version directly): "
    read BUMP_TYPE

    case "$BUMP_TYPE" in
        1) BUMP_TYPE="bugfix" ;;
        2) BUMP_TYPE="minor" ;;
        3) BUMP_TYPE="major" ;;
        4) printf "Enter version (e.g., 1.2.3): "; read BUMP_TYPE ;;
    esac
fi

NEW_VERSION=$(calculate_new_version "$BUMP_TYPE")

echo ""
echo "🔄 Bumping version: $CURRENT_VERSION → $NEW_VERSION"
echo ""

# ─── Apply Version ─────────────────────────────────────────────

case "$VERSION_SOURCE" in
    package.json)
        # npm version does package.json + package-lock.json
        npm version "$NEW_VERSION" --no-git-tag-version 2>/dev/null || \
        node -e "
            const fs = require('fs');
            const pkg = JSON.parse(fs.readFileSync('package.json', 'utf8'));
            pkg.version = '$NEW_VERSION';
            fs.writeFileSync('package.json', JSON.stringify(pkg, null, 2) + '\n');
        "
        echo "✅ Updated package.json"
        ;;
    Cargo.toml)
        sed -i.bak "0,/^version = .*/s//version = \"$NEW_VERSION\"/" Cargo.toml && rm -f Cargo.toml.bak
        echo "✅ Updated Cargo.toml"
        ;;
    pyproject.toml)
        sed -i.bak "0,/^version = .*/s//version = \"$NEW_VERSION\"/" pyproject.toml && rm -f pyproject.toml.bak
        echo "✅ Updated pyproject.toml"
        ;;
    version.json)
        node -e "
            const fs = require('fs');
            const v = JSON.parse(fs.readFileSync('version.json', 'utf8'));
            v.version = '$NEW_VERSION';
            fs.writeFileSync('version.json', JSON.stringify(v, null, 2) + '\n');
        "
        echo "✅ Updated version.json"
        ;;
    VERSION)
        echo "$NEW_VERSION" > VERSION
        echo "✅ Updated VERSION file"
        ;;
esac

# ─── Promote Changelog [Unreleased] (if exists) ───────────────

CHANGELOG="$PROJECT_ROOT/CHANGELOG.md"
TODAY=$(date +%Y-%m-%d)

if [ -f "$CHANGELOG" ] && grep -q "^\## \[Unreleased\]" "$CHANGELOG"; then
    UNRELEASED_CONTENT=$(awk '/^## \[Unreleased\]/{found=1; next} found && /^## /{exit} found{print}' "$CHANGELOG" | grep -v '^[[:space:]]*$' | wc -l | tr -d ' ')

    if [ "$UNRELEASED_CONTENT" -gt 0 ]; then
        # Cross-platform sed (macOS needs -i '', Linux needs -i)
        if [[ "$OSTYPE" == "darwin"* ]]; then
            sed -i '' "s/^## \[Unreleased\]/## [Unreleased]\n\n## [$NEW_VERSION] - $TODAY/" "$CHANGELOG"
        else
            sed -i "s/^## \[Unreleased\]/## [Unreleased]\n\n## [$NEW_VERSION] - $TODAY/" "$CHANGELOG"
        fi
        echo "📝 Promoted [Unreleased] → [$NEW_VERSION] - $TODAY in CHANGELOG.md"
    else
        echo "ℹ️  [Unreleased] section is empty — skipping CHANGELOG promotion"
    fi
fi

echo ""
echo "📋 Version bump complete!"
echo "   Old: $CURRENT_VERSION"
echo "   New: $NEW_VERSION"
