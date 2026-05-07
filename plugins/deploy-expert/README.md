# deploy-expert

A Claude Code plugin that turns "I need to deploy this" into one-command-per-environment, with sensible Dockerfiles, compose files, and a tiny dispatcher that handles Docker / Swarm / Fly.io / Render.

## What it does

- Interviews you about your project (and probes the filesystem first so it doesn't ask things it can answer itself).
- Generates a coherent set of files: `Dockerfile`, `docker-compose.yaml` (prod), `docker-compose.dev.yaml`, `scripts/deploy.sh`, `scripts/config-load.sh`, `config/deploy.config.yaml`, plus task-runner glue (`Makefile` / `package.json` / `Justfile` / `Taskfile.yml`).
- Wires config to [dotconfig](https://github.com/ericbusboom/dotconfig) when it's available, falls back to `.env.<env>` otherwise.
- Uses Docker contexts for remote credentials. No SSH details in scripts.
- Knows the difference between dev (bind-mount source, no restart) and prod (pinned tags, healthchecks, restart policy).

## Slash commands

| Command | What it does |
|---|---|
| `/deploy-init` | Interview + scaffold for a fresh project |
| `/deploy <env> [action]` | Run a deploy for an existing project (default action: `up`) |
| `/deploy-status` | Read-only survey of envs, contexts, what's running where |

## After setup, the only commands you type

```
make deploy-dev           # or npm run deploy:dev / just deploy-dev / task deploy:dev
make deploy-prod
make logs-prod
make down-prod
```

## Layout

```
deploy-expert/
  .claude-plugin/plugin.json
  skills/deploy/SKILL.md            # the brain
  commands/                         # slash commands
  scripts/                          # canonical deploy.sh, config-load.sh, swarm-secrets.sh, detect.sh
  templates/                        # Dockerfile/compose/swarm/fly/render/task-runner starters
  reference/                        # decision matrix, dotconfig + docker-contexts cheatsheets
```

## What's intentionally out of scope (v1)

- ECS / Fargate (CDK + IAM is a different beast).
- Kubernetes (use a different tool — Helm, kustomize).
- Render secrets via API (gated; you set them in the dashboard).
- CI integration (run `make deploy-prod` from your CI yourself; that's the point).
