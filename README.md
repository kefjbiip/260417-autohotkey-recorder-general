# AI Agent Project Scaffolding

Generic VS Code + GitHub Copilot settings for initializing any project with an AI-first development workflow.

## What This Is

A **reusable template** that provides:
- **Terminal-only communication** — hardened agent↔user feedback loop via terminal (not chat)
- **Auto-detecting check scripts** — works with Node.js, Python, Go, Rust, .NET, Java, Ruby, PHP
- **OS-agnostic tools** — Bash (.sh) + PowerShell (.ps1) + Node.js (.js) versions of everything
- **Scaffolding tiers** — agent adapts ceremony level to project size (disposable → production)
- **First-touch initialization** — agent auto-detects stack, fills in the slim agent overview, and scaffolds the root project overview on first run
- **Perplexity web research system** — structured research workflow with indexed batches, parallel prompts, and persistent results
- **Cross-session continuity** — root project overview tracks current state, decisions, preferences, next steps, and session logs across sessions
- **Cross-repo sync** — bidirectional markdown-based sync protocol for multi-repo projects
- **Auto-generated user README** — after first body of work, agent creates/updates a frictionless README with run instructions

## Quick Start

1. Copy this entire repo structure into your new project
2. Open in VS Code with GitHub Copilot
3. Start a Copilot chat — the agent will detect it's a fresh repo and initialize automatically

## Starting a New Project from This Template

Follow these steps to adopt this template for a brand-new project on your machine (example project name: `brother-printer-driver-mac`).

### Option A — Use GitHub's "Use this template" button (recommended)

1. On GitHub, click the green **"Use this template"** button at the top of this repo.
2. Give your new repo a name (e.g. `brother-printer-driver-mac`) and create it.
3. Clone your new repo locally:
   ```bash
   git clone https://github.com/<your-username>/brother-printer-driver-mac.git
   cd brother-printer-driver-mac
   ```
4. Open the folder in VS Code:
   ```bash
   code .
   ```
5. Start a Copilot chat — the agent will detect it's a fresh repo and walk you through initialization.

### Option B — Copy the template into an existing local folder

Use this approach when you've already created a folder on your machine and want to bring the template files into it.

**Step 1 — Create your project folder and open it in VS Code**

Create the folder through your OS file explorer (e.g. `brother-printer-driver-mac`), then open it in VS Code:

```bash
# macOS / Linux
code /path/to/brother-printer-driver-mac

# Windows (PowerShell)
code C:\Users\YourName\Projects\brother-printer-driver-mac
```

Or: in VS Code use **File → Open Folder…** and select your new folder.

**Step 2 — Open the integrated terminal**

In VS Code: **View → Terminal** (or `` Ctrl+` `` / `` Cmd+` ``).

**Step 3 — Clone this template repo into a temporary location and copy its files**

```bash
# macOS / Linux — clone into /tmp
git clone https://github.com/kefjbiip/260303_Copilot-Vs-code-settings.git /tmp/copilot-template

# Copy all template files (including hidden dot-files) into your project folder
cp -r /tmp/copilot-template/. .
```

```powershell
# Windows (PowerShell) — clone into C:\Temp
git clone https://github.com/kefjbiip/260303_Copilot-Vs-code-settings.git C:\Temp\copilot-template

# Copy all template files including hidden dot-files (e.g. .github, .vscode)
Get-ChildItem -Path "C:\Temp\copilot-template" -Force | Copy-Item -Destination . -Recurse -Force
```

**Step 4 — Remove the template's git history and start fresh**

```bash
# macOS / Linux
rm -rf .git
git init
git add .
git commit -m "feat: initial project scaffolding from copilot template"

# Windows (PowerShell)
Remove-Item -Recurse -Force .git
git init
git add .
git commit -m "feat: initial project scaffolding from copilot template"
```

**Step 5 — (Optional) Push to a new GitHub repo**

```bash
# Create a new repo on GitHub first, then:
git remote add origin https://github.com/<your-username>/brother-printer-driver-mac.git
git push -u origin HEAD
```

**Step 6 — Start building**

Open a Copilot chat in VS Code. The agent will detect it's a fresh repo, ask you a few questions about your project, and set everything up automatically.

## Structure

```
communication_layer.md            # User steering file (pre-typed instructions for agent)
project-overview.md              # Root project storyline, current state, and session logs
WORKFLOW.md                       # User-facing workflow quick reference
.github/
  copilot-instructions.md         # Core agent instructions (terminal loop, scaffolding tiers)
  AGENT_OVERVIEW.md               # Template — stable architecture and command map
  reinforcement-01-terminal-only.md   # Reinforcement: terminal-only gate
  reinforcement-02-checklist.md       # Reinforcement: implementation checklist
  reinforcement-03-final-anchor.md    # Reinforcement: final output gate
  agents/
    architecture-code-quality.agent.md  # Architecture quality agent
  workflows/
    build.yml                     # Multi-stack CI (Node, Python, Go, Rust, .NET)
.vscode/
  settings.json                   # Copilot settings + auto-approve patterns
  mcp.json                        # MCP server configuration (initially empty)
dev/
  dev_tools/
    ask_user.sh                   # Bash: terminal feedback helper
    ask_user.ps1                  # PowerShell: terminal feedback helper
    check.sh                      # Bash: auto-detecting quality checks
    check.ps1                     # PowerShell: auto-detecting quality checks
    sprint-complete.sh            # Bash: session wrap-up workflow
    version-bump.sh               # Bash: generic version bumping
  Terminal_Feedback_Loop_Agent_Instructions.md  # Deep-dive on the terminal loop
  perplexity/
    INDEX.md                      # Master index of all research batches
    [NNN]-[topic-name]/           # Research batch subfolder
      [NNN]-[letter]-prompt.md    # Prompt file(s) for Perplexity
      [NNN]-results/
        [NNN]-[letter]-result.md  # Result file(s) saved by user
  references/
    ecosystem.md                  # Cross-repo dependency map
    sync/
      outbound/                   # Sync requests written by agent for other repos
      inbound/                    # Sync responses brought back by user
      SYNC_TEMPLATE_OUTBOUND.md   # Template for routine cross-repo syncs
      SYNC_TEMPLATE_INIT.md       # Template for initialising sync with new repos
  code-review/                    # For future code reviews
  temp/                           # Agent scratch files (gitignored)
scripts/
  ask-user.js                     # Node.js: cross-platform feedback helper
```

## Scaffolding Tiers

| Tier | When | What the agent does |
|------|------|-------------------|
| **0 — Disposable** | < 100 lines, one-off script | Terminal loop only, no ceremony |
| **1 — Lightweight** | 100–500 lines, small utility | + Check script, basic overview |
| **2 — Standard** | 500–5000 lines, growing project | + CI, full overview, sprint workflow, changelog |
| **3 — Production** | 5000+ lines, shipped product | + Security, code review, full changelog |

The agent reassesses tier as the project grows and adds scaffolding incrementally.

## Supported Stacks

The check scripts auto-detect and support:
- **Node.js** (npm/yarn/pnpm/bun) — TypeScript, Vitest/Jest/Mocha, ESLint
- **Python** — mypy/pyright, pytest/unittest, ruff/flake8
- **Go** — go vet, go test, golangci-lint
- **Rust** — cargo check/test/clippy/build
- **.NET** — dotnet build/test
- **Java/Kotlin** — Gradle/Maven
- **Ruby** — RSpec/Rake
- **PHP** — PHPUnit

## The Terminal Communication Loop

The key innovation: agents communicate via **terminal** (not chat). This is a hardened solution to the problem where agents write responses in the chat panel that users never read.

All three scripts output `USER_FEEDBACK: <response>` when the user types — the agent parses this to continue the conversation.

## Web Research via Perplexity

When the agent needs external context (docs, troubleshooting, etc.), it uses a structured research workflow:

1. Agent **proactively** creates research prompt files in `dev/perplexity/[NNN]-[topic]/`
2. Agent batches multiple prompts when possible — you can run them in parallel Perplexity tabs
3. You paste each prompt into Perplexity and save the results as markdown files in the batch's results subfolder
4. Agent reads the results, updates `dev/perplexity/INDEX.md`, and continues working

Research is persistent and indexed — all prompts, results, findings, and knowledge gaps are tracked across sessions. See `WORKFLOW.md` for the detailed user workflow.

## Cross-Session Continuity

The agent maintains a **project overview** (`project-overview.md`) at the repo root that tracks:
- High-level project context
- The current state in one paragraph
- Todo items, blockers, gotchas, and learnings
- Project-specific user preferences
- The next logical steps
- Prepended session logs with prompt summaries, decisions, and outcomes

This gives every new session an immediate "what are we doing and what matters next" view without the user needing to restate context. Agents read the top sections first, then session logs in chunks only as far as needed.

## Cross-Repo Sync

For multi-repo projects (e.g., Electron app + VPS workflows + auth site), agents use a **bidirectional markdown-based sync protocol**:

1. Agent writes a sync request → user carries it to the other repo's agent
2. Other agent writes a response → user brings it back
3. Both repos stay aligned on shared interfaces, schemas, and deployment order

For repos that don't have this workflow yet, the agent writes an initialisation prompt that bootstraps the other repo's sync capability.

## Auto-Generated User README

After the agent completes the first meaningful body of work on a project, it automatically generates (or updates) the project's `README.md` with:
- What the project is (one sentence)
- Prerequisites
- Quick start — fewest steps from clone to running
- Usage instructions
- Configuration (env vars, etc.)

The agent prioritizes minimal friction — automating setup via scripts where practical so the user doesn't have to run many manual commands.

## Session Lifecycle

```
Session Start:
  Agent reads AGENT_OVERVIEW.md → project-overview.md → processes your prompt
  Agent prepends a session log scaffold immediately after startup reads and prompt review, before any further searching or implementation

During Session:
  Agent works autonomously → updates project-overview as context changes
  → checkpoints via terminal → you respond
  Agent proactively creates Perplexity research when needed

Session End (agent handles automatically):
  Update project-overview → update perplexity INDEX → update agent overview
  → check cross-repo changes → cleanup (clear comm layer, temp files)
  → commit → report via terminal
```
