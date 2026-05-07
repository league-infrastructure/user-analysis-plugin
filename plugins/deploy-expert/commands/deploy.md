---
description: Deploy this project to a named environment using its existing scripts/deploy.sh.
argument-hint: "<env> [up|down|logs|build|ps|secrets-sync]"
allowed-tools: Read, mcp__workspace__bash
---

# /deploy

Run a deploy for the named environment. This is a thin wrapper that:

1. Verifies `scripts/deploy.sh` and `config/deploy.config.yaml` exist. If not, tell the user to run `/deploy-init` first and stop.
2. Reads `config/deploy.config.yaml` to confirm the env exists.
3. Shows the user what's about to happen:
   - which compose files / backend
   - which docker context (if any)
   - which env vars will load (count only — never print values)
4. Asks for confirmation if the env is `prod` or `production`. Skip the prompt for dev/test.
5. Runs `scripts/deploy.sh <env> <action>` and streams output.

## Args

`<env>` — required. Must match a key in `config/deploy.config.yaml` `environments`.
`<action>` — optional, default `up`. One of: `up`, `down`, `logs`, `build`, `ps`, `secrets-sync`.

## Refusals

- If the env doesn't exist in `config/deploy.config.yaml`, list the available envs and stop.
- If `<action>` is `down` and `<env>` is prod, require explicit confirmation.
- If the user asks you to deploy without going through this command (e.g., "just push it"), still validate config first.
