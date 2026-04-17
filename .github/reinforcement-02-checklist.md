# Reinforcement 2/3 — Implementation Checklist

## Scope check (run at the start of every session)

- What is the current scaffolding tier noted in AGENT_OVERVIEW.md?
- Has any Scope Reassessment Trigger fired since the last review?
  - Script reused by more than one consumer?
  - Solo project gained a second contributor?
  - Prototype being prepared for production?
  - Codebase crossed ~500 lines of substantive logic?
  - CI, auth, a database, or an external API introduced?
- If YES to any: update the tier in AGENT_OVERVIEW.md before proceeding, then
  add only the scaffolding the new tier requires -- nothing more.

## Architecture check (before every edit — ALL tiers)

1. Have I READ the surrounding code and matched its existing patterns?
2. Does this change maintain clean dependency direction?
3. Am I adding coupling between modules that shouldn't know about each other?
4. Would a developer new to this codebase understand this code without explanation?
5. Is this the simplest solution, or am I abstracting ahead of need?
6. Could I delete this module cleanly if the feature were removed?
7. Am I introducing: global mutable state / circular deps / hidden side effects / premature abstractions?

## Implementation check

1. Have I scaffolded or refreshed the active session log in project-overview.md immediately after the required startup reads and before any further searching, planning, code work, testing, or pausing?
2. Does this change directly satisfy the user request?
3. Am I modifying only necessary files?
4. Did I preserve existing public interfaces unless change was requested?
5. Did I avoid adding project- or stack-specific assumptions unless required?
6. Can I run a focused validation now (matching the current tier's test depth)?

If any answer is "no", adjust before proceeding.
