# Workflow Quick Reference

> Your cheat sheet for working with the AI agent in this project.

---

## Communicating with the Agent

| Channel | How | When |
|---------|-----|------|
| **Terminal** | Agent talks to you here. Type responses + Enter. | Always — this is the primary channel |
| **`communication_layer.md`** | Write instructions in this file (project root) | Before skipping a tool call, or to steer the agent mid-session |

---

## Perplexity Research

When the agent needs web research:

1. **Agent creates prompt files** in `dev/perplexity/[batch-folder]/`
2. **Agent tells you via terminal** which prompts to send
3. **You paste each prompt** into Perplexity (or any search tool)
4. **You save results** as `[ID]-[letter]-result.md` in the batch's results subfolder
5. **You tell the agent** "done" in the terminal
6. **Agent reads the result files** and continues working

**Parallel tip**: The agent often batches multiple prompts. Open multiple Perplexity tabs and run them simultaneously.

### Folder Structure
```
dev/perplexity/
  INDEX.md                           # Master index (agent maintains)
  001-some-research-topic/
    001-a-prompt.md                  # Prompt to paste into Perplexity
    001-b-prompt.md                  # Another prompt (parallel batch)
    001-results/
      001-a-result.md                # You save Perplexity's response here
      001-b-result.md
```

---

## Cross-Repo Sync

When this project relates to other codebases:

1. **Agent writes a sync request** in `dev/references/sync/outbound/`
2. **You carry the document** to the other repo's agent session
3. **Other agent writes a response** → you bring it back
4. **Save the response** in `dev/references/sync/inbound/`
5. **Tell the agent** "sync response is in" via terminal

For new repos that do not have this workflow yet, the agent writes an **initialisation prompt** — just give it to the other repo's agent and it will set things up.

---

## Session Flow

```
Session Start:
  Agent reads → .github/AGENT_OVERVIEW.md → project-overview.md → your initial prompt
  Agent reads recent session logs in chunks only until enough context is gathered
  Agent immediately prepends a new session log scaffold before any further searching, planning, or implementation

During Session:
  Agent works autonomously → updates project-overview as understanding changes
  Agent checkpoints via terminal → you respond

Session End (agent does this):
  1. Update project-overview.md (current state, todo/blockers/gotchas/learnings, preferences, next steps, session log)
  2. Update AGENT_OVERVIEW.md (if architecture or commands changed)
  3. Update perplexity INDEX.md (if research was done)
  4. Update ecosystem.md (if cross-repo stuff changed)
  5. Cleanup: clear communication_layer.md, clean dev/temp/
  6. Commit
```

---

## Key Files

| File | Purpose | Who Writes |
|------|---------|-----------|
| `communication_layer.md` | Steer the agent mid-session | You |
| `project-overview.md` | Current state, continuity, preferences, and session logs | Agent |
| `.github/AGENT_OVERVIEW.md` | Stable architecture and command map | Agent |
| `dev/perplexity/INDEX.md` | Research history & findings | Agent |
| `dev/references/ecosystem.md` | Related repos & services map | Agent (you help) |
| `dev/references/sync/outbound/` | Sync requests to other repos | Agent |
| `dev/references/sync/inbound/` | Sync responses from other repos | You (save here) |
