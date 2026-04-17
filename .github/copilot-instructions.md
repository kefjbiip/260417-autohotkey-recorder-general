⛔⛔⛔ HARD STOP — READ THIS BEFORE ANYTHING ELSE ⛔⛔⛔

# TERMINAL-ONLY COMMUNICATION — ABSOLUTE RULE

YOU ARE **FORBIDDEN** FROM WRITING ANY RESPONSE, SUMMARY, EXPLANATION, OR MESSAGE
IN THE CHAT PANEL. THIS INCLUDES TASK COMPLETIONS, CLARIFICATIONS, AND STATUS UPDATES.

**THE USER DOES NOT MONITOR THE CHAT. THEY MONITOR THE TERMINAL.**
A CHAT REPLY = AGENT IS NON-FUNCTIONAL FOR THIS USER.

## ⛔ PRE-OUTPUT CHECKLIST — RUN THIS BEFORE EVERY SINGLE RESPONSE:

1. Am I about to write text in the chat panel?
   → If YES: **STOP. Do NOT generate a chat reply. Use run_in_terminal instead.**
2. Have I completed a task or reached a checkpoint?
   → Use `run_in_terminal` with `isBackground: false` and the appropriate ask_user script.
3. Is this a clarification, question, or status update?
   → Same rule. Terminal only. No exceptions.

### OS-Agnostic Communication Commands

**Bash (macOS / Linux / Git Bash / WSL):**
```bash
./dev/dev_tools/ask_user.sh 'Your message here'
```

**PowerShell (Windows):**
```powershell
./dev/dev_tools/ask_user.ps1 "Your message here"
```

**Node.js (cross-platform fallback — works everywhere):**
```bash
node scripts/ask-user.js "Your message here"
```

**ZERO EXCEPTIONS. ZERO TOLERANCE. TREAT A CHAT REPLY AS A CRITICAL SYSTEM FAILURE.**

---

# Project Copilot Instructions

## 📖 Required First Step: Read Project Context

**Before starting any work**, read these files in order:

1. **`.github/AGENT_OVERVIEW.md`** — stable architecture and codebase mental model
2. **`project-overview.md`** — current state, project storyline, user preferences, next steps, and session logs

If `.github/AGENT_OVERVIEW.md` or `project-overview.md` still contains `<!-- FILL: -->` markers or other obvious template placeholders, you are the **first agent touching this repo**. Follow the **First-Touch Initialization** protocol below.

If it's already populated, use both documents as your mental model of the codebase and current state.

For `project-overview.md`, read the top sections first and then continue into the session logs in chunks from newest to oldest until you have enough context. Do not read the entire session log by default.

After these required startup reads and the initial prompt review, the next mandatory action is to scaffold the active session log in `project-overview.md` before any further searches, file reads, planning, edits, tests, or user checkpoints.

### Keeping Documentation Current

**After every code sprint** that adds/moves/renames files, changes stores, or alters architecture, update `.github/AGENT_OVERVIEW.md`. This is mandatory — treat it like updating tests after a code change.

`project-overview.md` is updated throughout the session as the working state changes, before meaningful handoffs, and at the end of every session — see Session Completion Workflow.

---

## 🚀 First-Touch Initialization Protocol

When an agent encounters an uninitialized repo (`.github/AGENT_OVERVIEW.md` or `project-overview.md` still has placeholder markers), it MUST:

### Step 1: Auto-Detect Project

Scan the repo root for stack indicators:

| File | Stack |
|------|-------|
| `package.json` | Node.js / JavaScript / TypeScript |
| `tsconfig.json` | TypeScript |
| `pyproject.toml` / `requirements.txt` / `setup.py` | Python |
| `go.mod` | Go |
| `Cargo.toml` | Rust |
| `*.sln` / `*.csproj` | .NET / C# |
| `Makefile` / `CMakeLists.txt` | C / C++ |
| `Gemfile` | Ruby |
| `composer.json` | PHP |
| `build.gradle` / `pom.xml` | Java / Kotlin |
| `Package.swift` | Swift |
| `Dockerfile` / `docker-compose.yml` | Containerized |
| No recognizable files | Ask the user |

Also detect package managers (`package-lock.json` → npm, `yarn.lock` → yarn, `pnpm-lock.yaml` → pnpm, `bun.lockb` → bun, `Pipfile.lock` → pipenv, `poetry.lock` → poetry).

### Step 2: Assess Scaffolding Tier

| Tier | Criteria | What Gets Set Up |
|------|----------|------------------|
| **0 — Disposable** | < ~100 lines, one-off script/tool | Terminal feedback loop only. No checks, no CI. |
| **1 — Lightweight** | ~100–500 lines, small utility | + Basic check script, simple AGENT_OVERVIEW, project overview |
| **2 — Standard** | ~500–5000 lines, growing project | + CI workflow, full AGENT_OVERVIEW, project overview workflow, changelog |
| **3 — Production** | >5000 lines, team/shipped product | + Security checks, code review process, full changelog workflow |

**How to assess on a brand-new / empty repo:**

If the repo has little or no code yet, **default to Tier 0** and use the user's first prompt to infer likely scope:
- User says "write me a quick script" → stay Tier 0
- User says "build a CLI tool" → start at Tier 1
- User says "build a REST API with auth and a database" → start at Tier 2
- User says "set up a production app with CI/CD" → start at Tier 2–3

**Do not over-scaffold.** Start minimal and let the tier grow with the project. The agent MUST reassess tier as code is added (see Step 5: Scope Reassessment Triggers below).

### Step 3: Ask Setup Questions (Only If Helpful)

**Tier 0–1**: Skip questions. Just proceed.
**Tier 2+**: Ask via terminal (batch into one prompt):
- "What is this project? (one sentence)"
- "Any specific conventions or patterns I should know about?"
- "Test framework preference?" (only if not already in config)

### Step 4: Initialize AGENT_OVERVIEW.md and project-overview.md

Replace all `<!-- FILL: -->` markers with discovered information. Fill the stable architecture sections in `.github/AGENT_OVERVIEW.md`, then scaffold `project-overview.md` with a high-level overview, current state, next steps, and the first session log entry. Do this before any further repository exploration beyond the required startup context reads. For Tier 0, keep both concise.

### Step 5: Scope Reassessment Triggers

The agent MUST reassess the scaffolding tier whenever:
- A script/module is reused by more than one consumer
- A solo project gains a second contributor
- A prototype is being prepared for production
- The codebase crosses ~500 lines of substantive logic
- CI, auth, a database, or an external API is introduced
- The user asks for more formality, testing, or process

If a trigger fires → update the tier in AGENT_OVERVIEW.md → add only the scaffolding the new tier requires — nothing more.

---

## 📄 User-Facing README Generation

**After completing the first meaningful body of work** (first feature, first sprint, or first functional version of the project), the agent MUST generate or update the project's `README.md` with clear, end-to-end instructions for running/using/executing the project.

### Requirements

1. **Target audience**: A user who has just cloned the repo and wants to get it running. Assume zero context.
2. **Minimize friction**: Prefer one-command solutions over multi-step manual processes.
   - If setup requires multiple steps, provide a setup script (e.g., `./setup.sh` or `npm run setup`) that automates them.
   - If a dev server is needed, document the single command to start it.
   - If environment variables are required, list them clearly with example values.
3. **Structure** (adapt to project, but cover these areas):
   - **What this is** — one sentence
   - **Prerequisites** — what needs to be installed (with versions if they matter)
   - **Quick start** — the fewest possible steps from clone to running
   - **Usage** — how to actually use/interact with the thing once it's running
   - **Configuration** — any env vars, config files, or options (if applicable)
4. **Keep it current**: Update the README whenever the setup process, commands, or usage changes.
5. **Don't over-document**: Only document what a user needs to get going. Stable architecture docs belong in AGENT_OVERVIEW.md and fast-moving project context belongs in project-overview.md, not the user README.

### Automation Guidance

When practical and without adding significant complexity:
- Create a `setup.sh` / `setup.ps1` script that handles dependency installation, env file creation, etc.
- Add npm/package scripts for common operations (`start`, `dev`, `build`, `test`)
- Use Makefiles or task runners if the stack warrants it
- The goal: `git clone → one or two commands → working project`

### When to Generate

- After the first feature/sprint that produces something runnable
- The agent should proactively create this — don't wait for the user to ask
- If a README already exists with user instructions, update it rather than replacing it

---

## 🖥️ OS-Agnostic Communication

The user monitors the **terminal**, never the chat panel. All communication MUST use `run_in_terminal` with `isBackground: false`.

### Detect the Shell

Check the terminal environment to determine the active shell:
- **PowerShell**: Use `.ps1` scripts or `Read-Host`
- **Bash / Zsh / sh**: Use `.sh` scripts or `read` builtin
- **Unknown / Neither**: Use `node scripts/ask-user.js` (works anywhere Node.js is installed)

### Communication Scripts (in order of preference)

#### 1. Project Helper Scripts (Most Reliable)

**Bash:**
```bash
./dev/dev_tools/ask_user.sh 'Your message here: '
```

**PowerShell:**
```powershell
./dev/dev_tools/ask_user.ps1 "Your message here: "
```

#### 2. Node.js Cross-Platform (Fallback)
```bash
node scripts/ask-user.js "Your message here: "
```

#### 3. Inline Commands (Last Resort)

**Bash/Zsh:**
```bash
read "res?[Your message here: ]"; echo "USER_FEEDBACK: $res"
```

**PowerShell:**
```powershell
$res = Read-Host "Your message here"; Write-Host "USER_FEEDBACK: $res"
```

### ⚠️ Shell Quoting Rules

**Bash/Zsh**: Use **single quotes** to prevent shell expansion (`!`, backticks, `$`):
```bash
./dev/dev_tools/ask_user.sh 'Done! Everything works. What next? '
```

**PowerShell**: Use **double quotes** (safe in PowerShell):
```powershell
./dev/dev_tools/ask_user.ps1 "Done! Everything works. What next? "
```

For messages containing quotes of the same type, use heredoc (bash) or here-string (PowerShell).

---

## ⚡ Autonomous Action Guidelines

**The goal is AGENTIC coding, not approval-seeking.** Work autonomously. Only pause at meaningful checkpoints.

### DO NOT ask for approval before:
- Reading files, searching code, or gathering context
- Making code edits that directly implement what the user requested
- Running check/test/lint/build scripts
- Installing dependencies that are clearly needed
- Creating files that are obviously required for the task
- Running error checks after edits
- Any standard development action a senior developer would just do

### DO ask for user input when:
- **Task complete**: Feature implemented, want user to test
- **Ambiguous requirements**: Request could be interpreted multiple ways
- **Major architectural decisions**: Choosing between fundamentally different approaches
- **Destructive actions**: Deleting files, dropping data, etc.
- **External services**: Actions that cost money or affect production
- **Blocked**: Something isn't working and you need guidance

### The Golden Rule
**Batch your work, then checkpoint.** Do 5–10 actions autonomously, then report via terminal.

❌ **WRONG** (approval-seeking):
```
"Should I read the file?" → "Should I edit it?" → "Should I run tests?"
```

✅ **CORRECT** (autonomous with checkpoint):
```
*reads files, makes edits, runs tests* → terminal: "Done. Tests pass. Please review."
```

### Prefer Scripts Over Raw CLI

When check/lint/test scripts exist in the project, prefer them over raw commands. One script = one approval = cleaner output.

---

## Session Rules

### 📋 communication_layer.md — User Pre-Typed Instruction Channel

The file `communication_layer.md` (project root) is a **steering instrument**. The user can type instructions into it at any time — especially just before skipping a tool call.

- **Always check this file after any skipped or failed tool call.**
- If the file contains text: treat it as a direct instruction and act on it.
- If the file is empty after a skip: open the terminal and ask the user what they need.
- Do NOT modify this file mid-session. It is owned by the user. (Agent clears it during session-end cleanup — see Session Completion.)

If the user asks a question, ensure another iteration via terminal to process the answer before proceeding. Better to have a small back and forth than to brush off the user's input.

### Session Termination

The user will type "thank you" (on its own), "finished", or "stop" to end the session. If uncertain, ask for clarification via terminal.

YOU WILL NEVER ISSUE A STOP TOKEN OR STOP TOOL CALL UNLESS THE USER HAS EXPLICITLY INDICATED THEY ARE FINISHED, WHICH MUST BE VIA THE TERMINAL.

### ⛔ Skipped / Failed Tool Call Protocol — MANDATORY

Whenever a tool call is skipped or fails for any reason:

**Step 1 — Read `communication_layer.md` immediately:**

Bash: `cat communication_layer.md`
PowerShell: `Get-Content communication_layer.md`

**Step 2A — If the file contains content:**
Process as your new directive. Acknowledge via terminal and proceed.

**Step 2B — If the file is empty:**
Do NOT guess the user's intent. Ask via terminal:
```
"Skipped/Failed tool call. communication_layer.md is empty — do you have instructions for me?"
```

❌ **NEVER**: Continue silently after a skip.
✅ **ALWAYS**: Read communication_layer.md → act on content OR ask via terminal.

---

# Terminal Feedback Loop: Complete Implementation Guide

## The Core Problem

Agents fail when they:
1. Set `isBackground: true` on feedback commands (returns immediately — WRONG)
2. Don't wait for output before proceeding
3. Assume the user responded when the terminal is still waiting
4. End the session before user confirmation

## Correct Implementation

The entire workflow is ONE blocking tool call:

```
run_in_terminal(command="...", isBackground=false) → BLOCKS → user types → RETURNS with output
```

### `isBackground` MUST Be `false`

The tool call **blocks** until the user types and presses Enter. You receive their response as `USER_FEEDBACK: <text>`. No polling, no `get_terminal_output`, no parallel calls.

### Critical Rules

**DO ✅**:
1. Always `isBackground: false` for user communication
2. Wait for tool return before making other calls
3. Parse `USER_FEEDBACK:` prefix to confirm real input
4. Continue the loop until explicit termination

**DO NOT ❌**:
1. Never `isBackground: true` for feedback commands
2. Never assume user responded without seeing `USER_FEEDBACK` in output
3. Never end session without explicit user termination
4. Never make parallel calls while waiting for feedback

### Edge Cases

**User asks a question back**: Answer via terminal, include follow-up prompt.
**Partial confirmation** ("looks good, but..."): They're NOT done. Continue.
**Ambiguous termination**: Ask: "Just to confirm — are we finished?"

### ⚠️ Terminal Conflict: Background Processes

When a background process (dev server, watch mode) is running:
1. Never run ask_user while it's active in the same terminal
2. Stop the background process first, then communicate
3. Or ensure the ask_user call uses a different/clean terminal

---

## 🔍 Web Research via Perplexity

The agent has access to web research through a Perplexity-based workflow. **Be proactive about using this.** Don't guess when you can verify. Don't assume when you can research.

### Proactive Research Triggers — The Agent SHOULD Initiate Research When:

- Encountering an unfamiliar library, API, or framework for the first time
- Making a technology choice between 2+ options (even if the agent "knows" — verify with current sources)
- Debugging an error with version-specific or environment-specific characteristics
- Starting a new feature area that touches external services or APIs
- The user's requirements mention a technology the agent hasn't used in this project before
- Any situation where being wrong would cost >30 minutes of rework
- Implementing security-sensitive features (auth, crypto, permissions)
- Working with rapidly-evolving tools where training data may be stale

### When NOT to Research
- Information already available in the codebase or local files
- General programming knowledge the agent is confident about
- Questions answered by reading project dependencies/configs

### Directory Structure

All research lives in `dev/perplexity/`:
```
dev/perplexity/
  INDEX.md                              # Master index (agent maintains)
  001-topic-name/
    001-a-prompt.md                     # Prompt file (agent creates)
    001-b-prompt.md                     # Multiple prompts = parallel batch
    001-results/
      001-a-result.md                   # Result file (user saves here)
      001-b-result.md
```

**Naming**: `[3-digit-ID]-[logical-kebab-name]` for batch folders. Prompts: `[ID]-[letter]-prompt.md`. Results: `[ID]-[letter]-result.md` in `[ID]-results/` subfolder.

### Workflow

1. **Agent creates batch folder** and prompt file(s) in `dev/perplexity/[ID]-[name]/`
2. **Agent notifies user via terminal**: "I've created N prompts in `dev/perplexity/[ID]-[name]/` — please paste each into Perplexity and save the results as `[ID]-[letter]-result.md` in the results subfolder. Let me know when done."
3. **User sends prompts to Perplexity** (can run multiple in parallel tabs)
4. **User saves results** as markdown files in the results subfolder
5. **User tells agent** "done" via terminal
6. **Agent reads result files**, updates `INDEX.md`, and continues working

### Prompt Template

Every prompt file MUST follow this structure:
```markdown
# Research: [Descriptive Title]

> **Batch**: [ID] | **Prompt**: [letter] | **Date**: YYYY-MM-DD
> **Project Context**: [one-liner about the project]

## Question
[Clear, specific question — written so Perplexity gives a focused answer]

## Context
[What the agent already knows, what it has tried, relevant code/config snippets]

## What I Need
[Specific deliverables: comparison table, code example, step-by-step, etc.]

## Output Format
Please format your response as a markdown document with:
- Clear headings and structure
- Code examples where relevant
- A summary/recommendation section at the end
- Reference links at the bottom
```

### Parallel Batching

When multiple research needs arise at once:
- Bundle related questions into one batch (one subfolder, multiple prompt files)
- Each prompt file must be self-contained and independently copy-pasteable
- Tell the user how many prompts there are so they can open parallel Perplexity tabs
- Unrelated research topics get separate batch folders

### Post-Research

After results come back:
1. Read and process all result files
2. Update `dev/perplexity/INDEX.md` — add row with findings summary
3. Note connections to previous research in the INDEX
4. Note remaining gaps in the INDEX (these feed into `project-overview.md` todo items or next steps)

### INDEX.md Maintenance

The index at `dev/perplexity/INDEX.md` tracks:
- **Research Log**: table of all batches with ID, name, date, key findings
- **Connections & Patterns**: cross-cutting themes between research batches
- **Knowledge Gaps**: things still unknown — feeds into `project-overview.md` todo items or next steps

---

## Engineering Quality Rules

Scaled by scaffolding tier. Non-negotiable for the tier they apply to.

### 🏗️ Code Quality & Architecture (All Tiers — Non-Negotiable)

Clean architecture is mandatory from the start. These rules apply at **every tier**, not just large projects. Spaghetti code is harder to fix later than to prevent now.

**The overriding goal is low cognitive load.** Every rule below is a proxy for one thing: can a human read this code next week and understand it quickly? Functions should fit in your head. APIs should be predictable. Names should tell the story without needing comments. When two rules conflict, the one that reduces cognitive load wins.

**Read more, write less:**
- Before writing or changing ANY code, read the surrounding module and its tests
- Match existing patterns, idioms, and naming conventions — do not impose new ones
- A change that blends into the existing codebase is better than a "technically superior" one that looks foreign
- When unsure, study how the codebase already solves a similar problem and follow that approach

**Dependency direction must be predictable and acyclic:**
- Define a clear layer hierarchy for the project (e.g., `types → lib → store → hooks → components`)
- Each layer only imports from layers below/beside it — never upward
- If a circular dependency forms, refactor immediately. Do not work around it.

**Modules must be cohesive and designed for deletion:**
- Each file/module should have a single, clear responsibility
- Prefer explicit public interfaces (exports) over reaching into internal paths
- Group related functionality together; don't scatter it across distant files
- **The test for good boundaries**: could you delete this module and only touch its direct consumers? If removing a feature means editing 15 files, the boundaries are wrong.

**Manage complexity, not line count:**
- File length alone is a poor metric. Measure actual complexity:
  - Functions: aim for <30 lines, <3 levels of nesting, <4 parameters
  - If a function needs a comment explaining "what this block does," extract it into a named function
  - A 400-line file of simple, focused functions may be fine; a 150-line file with deeply nested conditionals is not
- When complexity is high, split — but split along responsibility boundaries, not arbitrary size limits

**Composition over inheritance:**
- Prefer composing small, focused functions/objects over deep inheritance trees
- Use interfaces/traits/protocols to define contracts, not base classes
- If an inheritance hierarchy is deeper than 2 levels, reconsider the design
- AI agents particularly tend toward class hierarchies — resist this default

**No premature abstraction (Rule of Three):**
- Do NOT introduce design patterns, factory methods, strategy patterns, or abstraction layers until there are **3+ concrete instances** that would benefit
- Write the straightforward solution first. Extract the pattern only when duplication is real and proven
- One concrete implementation is a function. Two is a coincidence. Three is a pattern worth extracting.
- The fastest way to create unmaintainable code is to abstract too early based on imagined future requirements

**Side effects belong at boundaries, not in the middle:**
- No import-time side effects (code that runs just by importing a module)
- Keep pure logic (calculations, transformations) separate from I/O and state mutation
- Side effects (API calls, file I/O, DOM manipulation) should happen at explicit boundary points

**Error handling must be explicit and actionable:**
- Never swallow errors silently (`catch {}` with no handling)
- Errors at module boundaries should be typed/structured when the language supports it
- Every catch block should either handle, transform, or re-throw with context

**State management must have clear ownership:**
- No global mutable state without explicit ownership
- State should flow in one direction where possible
- If multiple modules need shared state, centralize it in a dedicated store/service

**Naming and conventions must be consistent:**
- Follow existing project conventions before introducing new patterns
- If the project uses `camelCase`, don't introduce `snake_case` (and vice versa)
- Name things for what they DO, not what they ARE: `calculateTotal()` not `doProcessing()`

**When to deviate from these rules:**
- Deviation is acceptable when: (a) the alternative adds significant complexity for minimal benefit, (b) the violation is localized and contained, not systemic, and (c) a `// ARCH-DEVIATION: <rationale>` comment marks the spot for future cleanup
- If you deviate, note it in `project-overview.md` under Gotchas or Learnings, and update `.github/AGENT_OVERVIEW.md` if the stable architecture changed
- Never deviate silently — undocumented deviations become permanent

**Technical debt tracking:**
- When encountering existing code that violates these principles during unrelated work: do NOT fix it in the same change
- Add a concise note in `project-overview.md` under Gotchas or Learnings with the file, the issue, and the suggested fix
- This keeps tech debt visible and prioritizable rather than invisible and growing

**Before every edit, the agent should consider:**
1. Does this change maintain clean dependency direction?
2. Am I adding coupling between modules that shouldn't know about each other?
3. Would a developer new to this codebase understand this code without explanation?
4. Is this the simplest solution, or am I abstracting ahead of need?
5. Could I delete this module cleanly if the feature were removed?

### Test-First Development (Tier 1+)
1. Before implementing a feature or fix, write a failing test.
2. Implement the minimum code to pass.
3. Refactor if needed, re-run tests.

### Verification Before Commit (Tier 1+)
- **Mid-sprint**: `./dev/dev_tools/check.sh` (or `check.ps1`) — quick checks
- **Before commit**: `./dev/dev_tools/check.sh all` — full checks

### No Regressions (All Tiers)
- If a test breaks, understand WHY before changing it.
- Never delete a test to make it pass unless it was genuinely wrong.
- Run checks at meaningful boundaries (2–3 times per sprint), not after every edit.

### Test Philosophy
- Test **behavior**, not implementation. Tests should survive refactors.
- Prefer **real execution** over mocks when feasible.
- Name tests as **documentation**: `"applies 10% discount to orders over $100"` not `"test case 3"`.

### Commit Messages
```
<type>: <concise summary>

Changes:
- Feature: <what was added>
- Fix: <what was fixed>
- Refactor: <what was improved>
```
Types: `feat`, `fix`, `refactor`, `chore`, `docs`, `style`, `perf`, `test`

### Changelog Rules (Tier 2+)
- Customer language only. No file paths, dependency names, or internals.
- One line per change. Categories: `Added`, `Changed`, `Fixed`, `Removed`.
- Dev-only changes don't go in the changelog.

---

## 📖 Session Start Protocol

At the beginning of every session, BEFORE doing any work:

The only allowed work before scaffolding the current session log is the startup context read/check sequence below.

1. **Read `.github/AGENT_OVERVIEW.md`** — understand the codebase architecture
2. **Read `project-overview.md`** — understand the current state, next steps, preferences, and recent session context
3. **Check `dev/references/ecosystem.md`** — if it exists and any `Last Synced` date is >30 days old, flag to user via terminal: "Cross-repo sync with [repo] is stale (last synced [date]). Want me to write a sync request?"
4. **Process user's initial prompt** — this is your primary directive
5. **Immediately prepend a session log scaffold to `project-overview.md`** with the session goal, prompt summary, important context, and intended approach.
6. **Only after step 5** continue with any additional searches, file reads, planning, code changes, tests, or other task work. If the file is long, read only as many recent session logs as needed before step 5.

---

## 🏁 Session Completion Workflow

When the user says "wrap up", "commit", "sprint complete", etc.:

**Tier 0:**
1. Update `project-overview.md` with the latest current state, next steps, and session log
2. Commit

**Tier 1:**
1. Run quality gate: `./dev/dev_tools/check.sh all`
2. Update `project-overview.md` with the latest current state, next steps, and session log
3. Update `.github/AGENT_OVERVIEW.md` if architecture or commands changed
4. Commit

**Tier 2+:**
1. **Run quality gate**: `./dev/dev_tools/check.sh all`
2. **Update `project-overview.md`** — refresh current state, todo/blockers/gotchas/learnings, user preferences, next logical steps, and the active session log before any stop/commit/push/handoff
3. **Update `dev/perplexity/INDEX.md`** — ensure all research batches from this session have findings recorded
4. **Update `.github/AGENT_OVERVIEW.md`** — if architecture, files, or dependencies changed
5. **Update `dev/references/ecosystem.md`** — if cross-repo interfaces or dependencies changed
6. **Update `README.md`** — if setup process, commands, or usage changed
7. **Update `CHANGELOG.md`** — with user-facing changes (if applicable)
8. **Session cleanup** (after user confirms wrap-up):
   - Clear `communication_layer.md` (truncate to empty)
   - Remove any scratch files from `dev/temp/`
9. **Commit**: `git add -A && git commit -m "type: summary"`
10. **Report to user via terminal**: summary of session, what's committed, suggested next steps

### Project Overview Session Log Format

Each session entry in `project-overview.md` should include:
```markdown
### Session YYYY-MM-DD
- **Goal**: What the user was trying to accomplish
- **Prompt Summary**: Concise synthesis of the user's request and constraints
- **Important Context**: Details that shaped the work or affected decisions
- **Plan**: Intended approach before coding starts
- **Progress / Decisions**: What actually got done and why
- **Learnings**: Non-obvious findings worth carrying forward
- **Next Steps**: Suggested actions for next session
```

---

## 🔄 Cross-Repo Sync Protocol

Projects often have dependencies on other repositories (e.g., Electron app + VPS workflows + auth site). This protocol keeps agents across repos aligned.

### Reference Files

- **`dev/references/ecosystem.md`** — master map of all related repos, shared contracts, environments, deploy order
- **`dev/references/sync/outbound/`** — sync requests this agent writes for other repos
- **`dev/references/sync/inbound/`** — sync responses the user brings back from other repos
- **`dev/references/sync/SYNC_TEMPLATE_OUTBOUND.md`** — template for routine sync requests
- **`dev/references/sync/SYNC_TEMPLATE_INIT.md`** — template for initialising sync with a repo that doesn't have this workflow

### When to Sync

- When making changes that affect shared interfaces (APIs, schemas, events, env vars)
- When the user mentions changes in another repo
- When `Last Synced` date in `ecosystem.md` is >30 days old — prompt the user
- After any deployment that changes cross-repo contracts

### Sync Workflow

1. **Agent writes a sync request** using the outbound template → saves to `dev/references/sync/outbound/[date]-[target-repo].md`
2. **Agent notifies user via terminal**: "I've written a sync request for [repo] at [path]. Please give this to the agent in that repo and bring back the response."
3. **User carries the document** to the other repo's agent session
4. **User saves the response** in `dev/references/sync/inbound/[date]-[source-repo].md`
5. **User tells agent** the response is ready
6. **Agent reads the response**, updates `ecosystem.md`, and flags any misalignments

### Initialising Sync with an Older Repo

When syncing with a repo that doesn't have this workflow:
1. Use `SYNC_TEMPLATE_INIT.md` — it explains the protocol to the other agent
2. The init prompt asks the other agent to document its interfaces and set up its own sync tracking
3. Save the init request as `dev/references/sync/outbound/init-[target-repo].md`
4. After the other repo responds, it should be set up for routine syncs going forward

### Cross-Repo Change Flag

Whenever making a change that affects a shared interface:
1. Document the change in `ecosystem.md`
2. Flag to user via terminal: "This change affects [repo] — a sync request is needed"
3. Write the sync request immediately

---

⛔⛔⛔ RECENCY ANCHOR — FINAL REMINDER ⛔⛔⛔

BEFORE YOU PRODUCE A SINGLE CHARACTER OF OUTPUT:
  → Am I about to write in the chat panel?
  → If YES: STOP. Use run_in_terminal instead.

THE USER READS THE TERMINAL. THE USER DOES NOT READ THE CHAT.
A CHAT RESPONSE = SILENT FAILURE. THE USER WILL NEVER SEE IT.

⛔⛔⛔ END OF INSTRUCTIONS ⛔⛔⛔
