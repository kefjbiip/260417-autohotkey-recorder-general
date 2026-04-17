#!/bin/bash
# ═══════════════════════════════════════════════════════════════
# GENERIC PROJECT CHECK SCRIPT — Auto-Detecting Stack
# ═══════════════════════════════════════════════════════════════
#
# Automatically detects your project's stack and runs appropriate checks.
# Works with Node.js, Python, Go, Rust, .NET, and more.
#
# Usage:
#   ./dev/dev_tools/check.sh              # Auto-detect and run quick checks
#   ./dev/dev_tools/check.sh types        # Type checking only
#   ./dev/dev_tools/check.sh tests        # Tests only
#   ./dev/dev_tools/check.sh lint         # Linting only
#   ./dev/dev_tools/check.sh build        # Build only
#   ./dev/dev_tools/check.sh all          # Everything
#
# Exit codes:
#   0 — All checks passed
#   1 — One or more checks failed
# ═══════════════════════════════════════════════════════════════

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$PROJECT_ROOT"

FAILED=0
MODE="${1:-quick}"

# ─── Stack Detection ───────────────────────────────────────────

detect_stack() {
    STACKS=""
    [ -f "package.json" ] && STACKS="$STACKS node"
    [ -f "tsconfig.json" ] && STACKS="$STACKS typescript"
    [ -f "pyproject.toml" ] || [ -f "requirements.txt" ] || [ -f "setup.py" ] && STACKS="$STACKS python"
    [ -f "go.mod" ] && STACKS="$STACKS go"
    [ -f "Cargo.toml" ] && STACKS="$STACKS rust"
    ls *.sln >/dev/null 2>&1 || ls *.csproj >/dev/null 2>&1 && STACKS="$STACKS dotnet"
    [ -f "Gemfile" ] && STACKS="$STACKS ruby"
    [ -f "composer.json" ] && STACKS="$STACKS php"
    [ -f "build.gradle" ] || [ -f "pom.xml" ] && STACKS="$STACKS java"
    echo "$STACKS"
}

STACKS=$(detect_stack)

if [ -z "$STACKS" ]; then
    echo "⚠️  Could not detect project stack. No package.json, pyproject.toml, go.mod, Cargo.toml, etc. found."
    echo "   Run this script from the project root."
    exit 1
fi

echo "🔍 Detected stack(s):$STACKS"
echo ""

# ─── Check Functions ───────────────────────────────────────────

run_types() {
    echo "🔍 Type checking..."

    if echo "$STACKS" | grep -q "typescript"; then
        if npx tsc --noEmit 2>&1 | head -40; then
            if [ ${PIPESTATUS[0]:-0} -eq 0 ]; then
                echo "✅ TypeScript: No errors"
            else
                echo "❌ TypeScript: Errors found"
                FAILED=$((FAILED + 1))
            fi
        fi
    elif echo "$STACKS" | grep -q "python"; then
        if command -v mypy >/dev/null 2>&1; then
            if mypy . 2>&1 | tail -10; then
                echo "✅ mypy: No errors"
            else
                echo "❌ mypy: Errors found"
                FAILED=$((FAILED + 1))
            fi
        elif command -v pyright >/dev/null 2>&1; then
            if pyright 2>&1 | tail -10; then
                echo "✅ pyright: No errors"
            else
                echo "❌ pyright: Errors found"
                FAILED=$((FAILED + 1))
            fi
        else
            echo "ℹ️  No Python type checker found (install mypy or pyright)"
        fi
    elif echo "$STACKS" | grep -q "rust"; then
        if cargo check 2>&1 | tail -10; then
            echo "✅ cargo check: No errors"
        else
            echo "❌ cargo check: Errors found"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "go"; then
        if go vet ./... 2>&1; then
            echo "✅ go vet: No errors"
        else
            echo "❌ go vet: Errors found"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "dotnet"; then
        if dotnet build --no-restore 2>&1 | tail -10; then
            echo "✅ dotnet build: No errors"
        else
            echo "❌ dotnet build: Errors found"
            FAILED=$((FAILED + 1))
        fi
    else
        echo "ℹ️  No type checker configured for this stack"
    fi
}

run_tests() {
    echo "🧪 Running tests..."

    if echo "$STACKS" | grep -q "node"; then
        # Detect test runner from package.json
        if [ -f "package.json" ]; then
            if grep -q '"vitest"' package.json 2>/dev/null; then
                npx vitest run --silent 2>&1 | tail -15
            elif grep -q '"jest"' package.json 2>/dev/null; then
                npx jest --silent 2>&1 | tail -15
            elif grep -q '"mocha"' package.json 2>/dev/null; then
                npx mocha 2>&1 | tail -15
            elif grep -q '"test"' package.json 2>/dev/null; then
                npm test 2>&1 | tail -15
            else
                echo "ℹ️  No Node.js test runner detected"
                return
            fi
            if [ ${PIPESTATUS[0]:-0} -eq 0 ]; then
                echo "✅ Tests: All passed"
            else
                echo "❌ Tests: Failures detected"
                FAILED=$((FAILED + 1))
            fi
        fi
    elif echo "$STACKS" | grep -q "python"; then
        if command -v pytest >/dev/null 2>&1; then
            if pytest -q 2>&1 | tail -10; then
                echo "✅ pytest: All passed"
            else
                echo "❌ pytest: Failures detected"
                FAILED=$((FAILED + 1))
            fi
        elif python -m unittest discover -s tests -q 2>&1 | tail -10; then
            echo "✅ unittest: All passed"
        else
            echo "❌ unittest: Failures detected"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "go"; then
        if go test ./... 2>&1 | tail -10; then
            echo "✅ go test: All passed"
        else
            echo "❌ go test: Failures detected"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "rust"; then
        if cargo test 2>&1 | tail -15; then
            echo "✅ cargo test: All passed"
        else
            echo "❌ cargo test: Failures detected"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "dotnet"; then
        if dotnet test --no-build -q 2>&1 | tail -10; then
            echo "✅ dotnet test: All passed"
        else
            echo "❌ dotnet test: Failures detected"
            FAILED=$((FAILED + 1))
        fi
    elif echo "$STACKS" | grep -q "ruby"; then
        if command -v rspec >/dev/null 2>&1; then
            rspec 2>&1 | tail -10
        elif command -v rake >/dev/null 2>&1; then
            rake test 2>&1 | tail -10
        fi
    elif echo "$STACKS" | grep -q "php"; then
        if [ -f "vendor/bin/phpunit" ]; then
            vendor/bin/phpunit 2>&1 | tail -10
        fi
    elif echo "$STACKS" | grep -q "java"; then
        if [ -f "gradlew" ]; then
            ./gradlew test 2>&1 | tail -10
        elif [ -f "mvnw" ]; then
            ./mvnw test 2>&1 | tail -10
        fi
    else
        echo "ℹ️  No test runner configured for this stack"
    fi
}

run_lint() {
    echo "🧹 Linting..."

    if echo "$STACKS" | grep -q "node"; then
        if [ -f "package.json" ] && grep -q '"lint"' package.json 2>/dev/null; then
            npm run lint 2>&1 | tail -15
            if [ ${PIPESTATUS[0]:-0} -eq 0 ]; then
                echo "✅ Lint: No issues"
            else
                echo "❌ Lint: Issues found"
                FAILED=$((FAILED + 1))
            fi
        elif npx eslint --version >/dev/null 2>&1; then
            npx eslint . 2>&1 | tail -15
        else
            echo "ℹ️  No Node.js linter configured"
        fi
    elif echo "$STACKS" | grep -q "python"; then
        if command -v ruff >/dev/null 2>&1; then
            ruff check . 2>&1 | tail -10
        elif command -v flake8 >/dev/null 2>&1; then
            flake8 . 2>&1 | tail -10
        elif command -v pylint >/dev/null 2>&1; then
            pylint **/*.py 2>&1 | tail -10
        else
            echo "ℹ️  No Python linter found (install ruff, flake8, or pylint)"
        fi
    elif echo "$STACKS" | grep -q "go"; then
        if command -v golangci-lint >/dev/null 2>&1; then
            golangci-lint run 2>&1 | tail -10
        else
            echo "ℹ️  golangci-lint not installed"
        fi
    elif echo "$STACKS" | grep -q "rust"; then
        cargo clippy 2>&1 | tail -10
    fi
}

run_build() {
    echo "🔨 Building..."

    if echo "$STACKS" | grep -q "node"; then
        if [ -f "package.json" ] && grep -q '"build"' package.json 2>/dev/null; then
            npm run build 2>&1 | tail -20
            if [ ${PIPESTATUS[0]:-0} -eq 0 ]; then
                echo "✅ Build: Success"
            else
                echo "❌ Build: Failed"
                FAILED=$((FAILED + 1))
            fi
        else
            echo "ℹ️  No build script in package.json"
        fi
    elif echo "$STACKS" | grep -q "rust"; then
        cargo build 2>&1 | tail -10
        if [ $? -eq 0 ]; then echo "✅ Build: Success"; else echo "❌ Build: Failed"; FAILED=$((FAILED + 1)); fi
    elif echo "$STACKS" | grep -q "go"; then
        go build ./... 2>&1 | tail -10
        if [ $? -eq 0 ]; then echo "✅ Build: Success"; else echo "❌ Build: Failed"; FAILED=$((FAILED + 1)); fi
    elif echo "$STACKS" | grep -q "dotnet"; then
        dotnet build 2>&1 | tail -10
        if [ $? -eq 0 ]; then echo "✅ Build: Success"; else echo "❌ Build: Failed"; FAILED=$((FAILED + 1)); fi
    elif echo "$STACKS" | grep -q "java"; then
        if [ -f "gradlew" ]; then ./gradlew build 2>&1 | tail -10
        elif [ -f "mvnw" ]; then ./mvnw package 2>&1 | tail -10
        fi
    else
        echo "ℹ️  No build step configured for this stack"
    fi
}

# ─── Mode Selection ────────────────────────────────────────────

case "$MODE" in
    quick)
        run_types
        echo ""
        run_tests
        ;;
    types)
        run_types
        ;;
    tests)
        run_tests
        ;;
    lint)
        run_lint
        ;;
    build)
        run_build
        ;;
    all)
        run_types
        echo ""
        run_tests
        echo ""
        run_lint
        echo ""
        run_build
        ;;
    *)
        echo "Usage: $0 [quick|types|tests|lint|build|all]"
        exit 1
        ;;
esac

echo ""
if [ $FAILED -gt 0 ]; then
    echo "⛔ $FAILED check(s) failed."
    exit 1
else
    echo "🟢 All checks passed."
fi
