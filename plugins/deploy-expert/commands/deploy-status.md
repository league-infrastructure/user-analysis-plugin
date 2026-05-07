---
description: Show what's deployed where for this project — current docker context, configured envs, last-deployed image tags, running services.
allowed-tools: Read, mcp__workspace__bash
---

# /deploy-status

Survey the project's deployment state and report a punch list:

1. Read `config/deploy.config.yaml`. List each environment with its backend.
2. For each `compose`/`swarm` env with a configured context: check whether the context exists locally (`docker context inspect`). Mark missing ones.
3. Show the *current* docker context (`docker context show`).
4. For local/current-context envs, run `docker compose ps` (with the right `-f` files) and show running services.
5. For Fly envs: `flyctl status --app <app>`.
6. For Render envs: print the dashboard URL — Render's CLI is read-only.
7. Summarize: which envs are reachable, which need setup, anything off (services restarting, missing contexts, etc.).

Don't take any actions. Read-only.
