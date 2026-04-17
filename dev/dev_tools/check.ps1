# ═══════════════════════════════════════════════════════════════
# GENERIC PROJECT CHECK SCRIPT — Auto-Detecting Stack (PowerShell)
# ═══════════════════════════════════════════════════════════════
#
# PowerShell equivalent of check.sh. Auto-detects stack and runs checks.
# Works on Windows natively and on macOS/Linux via PowerShell Core.
#
# Usage:
#   ./dev/dev_tools/check.ps1              # Auto-detect and run quick checks
#   ./dev/dev_tools/check.ps1 types        # Type checking only
#   ./dev/dev_tools/check.ps1 tests        # Tests only
#   ./dev/dev_tools/check.ps1 lint         # Linting only
#   ./dev/dev_tools/check.ps1 build        # Build only
#   ./dev/dev_tools/check.ps1 all          # Everything
#
# Exit codes:
#   0 — All checks passed
#   1 — One or more checks failed
# ═══════════════════════════════════════════════════════════════

param(
    [Parameter(Position=0)]
    [ValidateSet("quick", "types", "tests", "lint", "build", "all")]
    [string]$Mode = "quick"
)

$ErrorActionPreference = "Continue"
$ProjectRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
Set-Location $ProjectRoot

$Failed = 0

# ─── Stack Detection ───────────────────────────────────────────

$Stacks = @()
if (Test-Path "package.json")      { $Stacks += "node" }
if (Test-Path "tsconfig.json")     { $Stacks += "typescript" }
if ((Test-Path "pyproject.toml") -or (Test-Path "requirements.txt") -or (Test-Path "setup.py")) { $Stacks += "python" }
if (Test-Path "go.mod")            { $Stacks += "go" }
if (Test-Path "Cargo.toml")        { $Stacks += "rust" }
if ((Get-ChildItem -Filter "*.sln" -ErrorAction SilentlyContinue) -or (Get-ChildItem -Filter "*.csproj" -ErrorAction SilentlyContinue)) { $Stacks += "dotnet" }
if (Test-Path "Gemfile")           { $Stacks += "ruby" }
if (Test-Path "composer.json")     { $Stacks += "php" }
if ((Test-Path "build.gradle") -or (Test-Path "pom.xml")) { $Stacks += "java" }

if ($Stacks.Count -eq 0) {
    Write-Host "⚠️  Could not detect project stack. No package.json, pyproject.toml, go.mod, etc. found." -ForegroundColor Yellow
    exit 1
}

Write-Host "🔍 Detected stack(s): $($Stacks -join ', ')" -ForegroundColor Cyan
Write-Host ""

# ─── Check Functions ───────────────────────────────────────────

function Run-Types {
    Write-Host "🔍 Type checking..." -ForegroundColor Cyan

    if ($Stacks -contains "typescript") {
        $output = & npx tsc --noEmit 2>&1
        $output | Select-Object -Last 20 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ TypeScript: No errors" -ForegroundColor Green
        } else {
            Write-Host "❌ TypeScript: Errors found" -ForegroundColor Red
            $script:Failed++
        }
    }
    elseif ($Stacks -contains "python") {
        if (Get-Command mypy -ErrorAction SilentlyContinue) {
            & mypy . 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } elseif (Get-Command pyright -ErrorAction SilentlyContinue) {
            & pyright 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host "ℹ️  No Python type checker found (install mypy or pyright)"
        }
    }
    elseif ($Stacks -contains "rust") {
        & cargo check 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ cargo check: No errors" -ForegroundColor Green }
        else { Write-Host "❌ cargo check: Errors found" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "go") {
        & go vet ./... 2>&1 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ go vet: No errors" -ForegroundColor Green }
        else { Write-Host "❌ go vet: Errors found" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "dotnet") {
        & dotnet build --no-restore 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ dotnet build: No errors" -ForegroundColor Green }
        else { Write-Host "❌ dotnet build: Errors found" -ForegroundColor Red; $script:Failed++ }
    }
    else {
        Write-Host "ℹ️  No type checker configured for this stack"
    }
}

function Run-Tests {
    Write-Host "🧪 Running tests..." -ForegroundColor Cyan

    if ($Stacks -contains "node") {
        $pkgJson = Get-Content "package.json" -Raw -ErrorAction SilentlyContinue
        if ($pkgJson -match '"vitest"') {
            & npx vitest run --silent 2>&1 | Select-Object -Last 15 | ForEach-Object { Write-Host $_ }
        } elseif ($pkgJson -match '"jest"') {
            & npx jest --silent 2>&1 | Select-Object -Last 15 | ForEach-Object { Write-Host $_ }
        } elseif ($pkgJson -match '"test"') {
            & npm test 2>&1 | Select-Object -Last 15 | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host "ℹ️  No Node.js test runner detected"
            return
        }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ Tests: All passed" -ForegroundColor Green }
        else { Write-Host "❌ Tests: Failures detected" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "python") {
        if (Get-Command pytest -ErrorAction SilentlyContinue) {
            & pytest -q 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } else {
            & python -m unittest discover -s tests -q 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ Tests: All passed" -ForegroundColor Green }
        else { Write-Host "❌ Tests: Failures detected" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "go") {
        & go test ./... 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ go test: All passed" -ForegroundColor Green }
        else { Write-Host "❌ go test: Failures detected" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "rust") {
        & cargo test 2>&1 | Select-Object -Last 15 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ cargo test: All passed" -ForegroundColor Green }
        else { Write-Host "❌ cargo test: Failures detected" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "dotnet") {
        & dotnet test -q 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ dotnet test: All passed" -ForegroundColor Green }
        else { Write-Host "❌ dotnet test: Failures detected" -ForegroundColor Red; $script:Failed++ }
    }
    else {
        Write-Host "ℹ️  No test runner configured for this stack"
    }
}

function Run-Lint {
    Write-Host "🧹 Linting..." -ForegroundColor Cyan

    if ($Stacks -contains "node") {
        $pkgJson = Get-Content "package.json" -Raw -ErrorAction SilentlyContinue
        if ($pkgJson -match '"lint"') {
            & npm run lint 2>&1 | Select-Object -Last 15 | ForEach-Object { Write-Host $_ }
            if ($LASTEXITCODE -eq 0) { Write-Host "✅ Lint: No issues" -ForegroundColor Green }
            else { Write-Host "❌ Lint: Issues found" -ForegroundColor Red; $script:Failed++ }
        } else {
            Write-Host "ℹ️  No lint script in package.json"
        }
    }
    elseif ($Stacks -contains "python") {
        if (Get-Command ruff -ErrorAction SilentlyContinue) {
            & ruff check . 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } elseif (Get-Command flake8 -ErrorAction SilentlyContinue) {
            & flake8 . 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } else {
            Write-Host "ℹ️  No Python linter found (install ruff or flake8)"
        }
    }
    elseif ($Stacks -contains "rust") {
        & cargo clippy 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
    }
    elseif ($Stacks -contains "go") {
        if (Get-Command golangci-lint -ErrorAction SilentlyContinue) {
            & golangci-lint run 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        }
    }
}

function Run-Build {
    Write-Host "🔨 Building..." -ForegroundColor Cyan

    if ($Stacks -contains "node") {
        $pkgJson = Get-Content "package.json" -Raw -ErrorAction SilentlyContinue
        if ($pkgJson -match '"build"') {
            & npm run build 2>&1 | Select-Object -Last 20 | ForEach-Object { Write-Host $_ }
            if ($LASTEXITCODE -eq 0) { Write-Host "✅ Build: Success" -ForegroundColor Green }
            else { Write-Host "❌ Build: Failed" -ForegroundColor Red; $script:Failed++ }
        } else {
            Write-Host "ℹ️  No build script in package.json"
        }
    }
    elseif ($Stacks -contains "rust") {
        & cargo build 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ Build: Success" -ForegroundColor Green }
        else { Write-Host "❌ Build: Failed" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "go") {
        & go build ./... 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ Build: Success" -ForegroundColor Green }
        else { Write-Host "❌ Build: Failed" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "dotnet") {
        & dotnet build 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        if ($LASTEXITCODE -eq 0) { Write-Host "✅ Build: Success" -ForegroundColor Green }
        else { Write-Host "❌ Build: Failed" -ForegroundColor Red; $script:Failed++ }
    }
    elseif ($Stacks -contains "java") {
        if (Test-Path "gradlew.bat") {
            & .\gradlew.bat build 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        } elseif (Test-Path "mvnw.cmd") {
            & .\mvnw.cmd package 2>&1 | Select-Object -Last 10 | ForEach-Object { Write-Host $_ }
        }
    }
    else {
        Write-Host "ℹ️  No build step configured for this stack"
    }
}

# ─── Mode Selection ────────────────────────────────────────────

switch ($Mode) {
    "quick" {
        Run-Types
        Write-Host ""
        Run-Tests
    }
    "types" { Run-Types }
    "tests" { Run-Tests }
    "lint"  { Run-Lint }
    "build" { Run-Build }
    "all" {
        Run-Types; Write-Host ""
        Run-Tests; Write-Host ""
        Run-Lint; Write-Host ""
        Run-Build
    }
}

Write-Host ""
if ($Failed -gt 0) {
    Write-Host "⛔ $Failed check(s) failed." -ForegroundColor Red
    exit 1
} else {
    Write-Host "🟢 All checks passed." -ForegroundColor Green
}
