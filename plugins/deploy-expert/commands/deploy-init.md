---
description: Interview the user and scaffold a complete Docker-based deployment for the current project (Dockerfiles, compose files, deploy script, task-runner targets, dotconfig integration).
argument-hint: "[--non-interactive]"
allowed-tools: Read, Write, Edit, Glob, Grep, AskUserQuestion, TaskCreate, TaskUpdate, mcp__workspace__bash
---

# /deploy-init

Bootstrap a deployment for this project. Load the `deploy` skill and follow its playbook.

## Phase 1 — Probe (silent)

Run `bash <plugin-root>/scripts/detect.sh "$PWD"` and read the JSON. Use `which dotconfig` and `docker context ls` to fill in anything detect.sh didn't cover.

## Phase 2 — Interview

Ask the user only the questions whose answers the probe didn't reveal. Use `AskUserQuestion`. Cover, in order:

1. **Environments needed** (multi-select: dev, prod, test, staging, other). Default: dev + prod.
2. **Destination per environment**:
   - dev: local docker / remote docker context / fly / render / swarm
   - prod: same options
3. **Topology**: single service / web+worker / web+db / web+worker+db / external db.
4. **Config source**: dotconfig (existing/new) / plain `.env.<env>` / both.
5. **Build strategy** per environment (see `reference/build-strategies.md`):
   - **build-on-remote** — only valid for plain compose, never swarm. Compose has `build:`, no registry needed.
   - **push-to-ghcr** — multi-arch buildx + GHCR. Required for swarm; the right default for prod compose. Generates `scripts/build_image.sh`. Auth: `GITHUB_TOKEN` only — do NOT add username env-var fallbacks.
   - **ssh-load** — `docker save | ssh … docker load`. Only when the user explicitly says no registry is reachable.
   Version bumping is external (`clasi version bump`); the build script must not embed it.
6. **Task runner(s)**: Make / npm scripts / Just / Taskfile (multi-select).
7. **Domain + reverse proxy** (only if a destination is non-PaaS). Default: an **external Caddy** (caddy-docker-proxy) already runs on the host — add Caddy labels to the compose services. For swarm, labels go under `deploy.labels`, not service-level `labels`. Only deploy Caddy itself in this project, or use Traefik / bare port, if the user explicitly says so.
8. **Wildcard domain.** Probe `docker context inspect <ctx> --format '{{.Endpoints.docker.Host}}'` to get the SSH host — that's almost always the wildcard root (e.g. `ssh://deploy@ps.jointheleague.org` → `<app>.ps.jointheleague.org`). Offer the inferred hostname as the default; only ask if the probe fails or the user wants something else. See `reference/caddy-labels.md`.

Don't ask things the probe answered. Don't ask 15 questions; cap at 5 plus follow-ups.

## Phase 3 — Plan

Print a short plan: which files will be created or modified. Examples:

> I'm going to create:
>   - Dockerfile (Python, multi-stage, non-root)
>   - docker-compose.yaml (web + db postgres:16)
>   - docker-compose.dev.yaml (bind-mount, dev command)
>   - scripts/deploy.sh, scripts/config-load.sh
>   - config/deploy.config.yaml (dev → local, prod → context `lab-prod`)
>   - Makefile + package.json scripts
>   - .dockerignore (extending existing if present)
>
> I'm NOT going to:
>   - touch your existing config/ directory
>   - create or modify .env files
>
> Proceed? (yes / change something)

Wait for confirmation.

## Phase 4 — Generate

Copy templates from `<plugin-root>/templates/` into the project, substituting placeholders:

| Placeholder | Source |
|---|---|
| `{{APP_NAME}}` | basename of git remote, or project dir |
| `{{DEFAULT_PORT}}` | language default (Node 3000, Python 8000, Go 8080) or user-specified |
| `{{PROD_CONTEXT}}` | answer from interview |
| `{{FLY_REGION}}`, `{{RENDER_REGION}}` | answer from interview |

For each generated file, **diff before write** if the file already exists. Show the diff and ask before overwriting.

## Phase 5 — Validate

Run, in this order:

```
bash -n scripts/deploy.sh
bash -n scripts/config-load.sh
docker compose -f docker-compose.yaml config >/dev/null
docker compose -f docker-compose.yaml -f docker-compose.dev.yaml config >/dev/null
make -n deploy-dev   # if Makefile chosen
```

Report any failures and fix them before saying done.

## Phase 6 — Hand-off

Tell the user, in this exact form:

> Done. To deploy:
>   - dev:  `make deploy-dev`     (or `npm run deploy:dev` / `just deploy-dev` / `task deploy:dev`)
>   - prod: `make deploy-prod`    (after creating docker context: `docker context create lab-prod --docker host=ssh://user@host`)
>
> What's missing / TODO:
>   - …

Stop. Don't run a deploy unless the user asks.

## Edge cases

- **Files already present**: never silently overwrite. Show diff, ask, or rename to `.deploy-expert.bak`.
- **No git remote**: ask for project name, don't fail.
- **`docker` not installed**: stop and tell the user, don't generate Compose files that won't validate.
- **dotconfig not installed but `config/` exists**: warn and offer to install (`pipx install dotconfig`).
