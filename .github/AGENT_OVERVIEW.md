# Agent Overview

> **Purpose**: Give AI agents the stable architecture and workflow context for this codebase.
> **Maintenance rule**: Update this document when the stack, architecture, directory layout, or core commands change.
> **Scope rule**: Keep fast-moving session context in `project-overview.md`, not here.

---

**Scaffolding Tier**: <!-- FILL: 0 | 1 | 2 | 3 -->
**Last Updated**: <!-- FILL: YYYY-MM-DD -->

---

## Project Identity

<!-- FILL: One stable paragraph describing what this project is and who it is for. -->

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
<!-- FILL: Add rows for each layer of your stack. Examples: -->
<!-- | Language | TypeScript | -->
<!-- | Framework | React / Express / Django / etc. | -->
<!-- | Database | PostgreSQL / MongoDB / etc. | -->
<!-- | Build | Vite / Webpack / cargo / go build / etc. | -->
<!-- | Testing | Vitest / Jest / pytest / go test / etc. | -->
<!-- | Deployment | Docker / Vercel / AWS / etc. | -->

---

## Architecture

<!-- FILL: Describe the stable high-level architecture. Include: -->
<!-- - Layer hierarchy (what imports what) -->
<!-- - Process architecture (if multi-process) -->
<!-- - Core data flow (how user input becomes output) -->

### Directory Structure

<!-- FILL: Describe the key directories and what belongs in each. -->
```
src/           # (describe)
tests/         # (describe)
scripts/       # (describe)
```

---

## Key Patterns

<!-- FILL: List the 3-5 most important stable conventions in this codebase. -->
<!-- Examples: -->
<!-- 1. All API calls go through src/api/client.ts — never call fetch directly -->
<!-- 2. State management uses X pattern with Y library -->
<!-- 3. Error handling uses Result<T, E> at module boundaries -->
<!-- 4. Tests use factory helpers in tests/helpers/ -->

---

## Commands

<!-- FILL: The commands an agent needs to run this project. -->
```bash
# Development
# npm run dev / python manage.py runserver / cargo run / etc.

# Testing
# npm test / pytest / go test ./... / cargo test / etc.

# Building
# npm run build / cargo build --release / etc.

# Linting
# npm run lint / ruff check . / golangci-lint run / etc.

# Type checking (if applicable)
# npx tsc --noEmit / mypy . / etc.
```

---

## Stable References

- Fast-moving project context, current state, user preferences, and session logs live in `project-overview.md`.
- Cross-repo relationships and shared contracts live in `dev/references/ecosystem.md`.
