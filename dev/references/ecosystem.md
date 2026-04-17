# Project Ecosystem

> **Purpose**: Map all repos, services, and systems that interact with this codebase.
> **Maintained by**: Agent — updated when cross-repo dependencies change.
> **Sync protocol**: See [Cross-Repo Sync](#cross-repo-sync-protocol) below.

---

## Related Repositories

| Repo | Purpose | Relationship | Key Interfaces | Last Synced |
|------|---------|-------------|----------------|-------------|
<!-- Agent fills this when user describes related repos -->
<!-- Example: | vps-n8n-workflows | VPS automation | Receives webhooks from this app | REST API /api/webhooks/* | 2026-03-30 | -->

---

## Shared Contracts

<!-- APIs, schemas, event formats, env vars, or conventions that span repos -->

---

## Environment Map

| Environment | This Repo | <!-- other repo --> | <!-- other repo --> |
|-------------|-----------|---------------------|---------------------|
<!-- | Local dev | localhost:3000 | localhost:4000 | — | -->
<!-- | Staging | staging.app.com | staging-auth.app.com | staging-vps.app.com | -->
<!-- | Production | app.com | auth.app.com | vps.app.com | -->

---

## Deployment Dependencies

<!-- What needs to deploy in what order? -->

---

## Cross-Repo Sync Protocol

When this project has dependencies on (or is depended on by) other repositories, agents use a **bidirectional markdown-based sync** to stay in alignment.

### How Sync Works

1. **This agent writes a sync request** → saved to `dev/references/sync/outbound/`
2. **User carries the sync request** to the other repo's agent (paste as context or save in that repo)
3. **Other repo's agent writes a sync response** → user brings it back
4. **This agent reads the response** → saved to `dev/references/sync/inbound/`, updates ecosystem.md

### When to Sync

- At session start if `Last Synced` date in the table above is >30 days old
- When making changes that affect shared interfaces (APIs, schemas, events)
- When the user mentions changes in another repo
- After any deployment that changes cross-repo contracts

### Sync Request Format

See `dev/references/sync/outbound/` for the template. Each request includes:
- What this repo needs to know from the other repo
- What has changed in this repo since last sync
- Specific questions about interfaces/contracts

### Initialising Sync in an Older Repo

When syncing with a repo that doesn't have this workflow yet, the agent writes an **initialisation prompt** that:
1. Explains the cross-repo sync protocol
2. Asks the other repo's agent to document its relevant interfaces
3. Requests a structured response the user can bring back

These initialisation prompts are saved in `dev/references/sync/outbound/` with an `init-` prefix.

---

## Cross-Repo Change Protocol

When making changes that affect shared interfaces:
1. Document the change in this file
2. Note which other repos need updates
3. Flag to user via terminal: "This change requires a corresponding update in [repo]"
4. Write a sync request for the affected repo(s)
