# Cross-Repo Sync: Initialisation Request

> **From**: [this-repo-name]
> **To**: [target-repo-name] (this is your first sync request)
> **Date**: YYYY-MM-DD

---

## What This Is

We use a **cross-repo sync protocol** to keep related codebases aligned. This is the first sync request — it sets up the workflow.

### How It Works

1. Each repo maintains a `dev/references/ecosystem.md` that maps related repos and shared interfaces
2. Periodically (or when changes occur), agents write sync requests as markdown documents
3. The user carries these documents between repos (copy-paste or save as file)
4. Each agent reads incoming syncs, updates its own docs, and writes a response
5. The user brings the response back to the requesting repo

This takes 1-2 round trips and keeps both repos' agents aware of the current state of shared interfaces.

---

## What We Need You To Set Up

Please create (or update) your documentation to include:

1. **Your relevant interfaces** — any APIs, schemas, webhooks, events, or shared contracts that our repo interacts with
2. **Your current environment** — URLs/ports for local dev, staging, production
3. **Your deployment process** — how and when you deploy, any dependencies on our repo
4. **Your tech stack summary** — enough for our agent to understand how to interact

---

## What Our Repo Provides to Yours

<!-- Document what this repo exposes that the target repo consumes -->

---

## What Our Repo Consumes From Yours

<!-- Document what this repo needs from the target repo -->

---

## Response Format

Please respond with a structured markdown document containing:
1. Your answers to the setup questions above
2. Any questions you have about our interfaces
3. Confirmation that you've documented the sync protocol on your side

Save the response as a markdown file — the user will bring it back to us.
