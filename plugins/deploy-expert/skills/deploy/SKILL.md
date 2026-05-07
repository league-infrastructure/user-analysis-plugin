---
name: deploy
description: Use this skill whenever the user wants to set up, generate, or run a Docker-based deployment for a project — including straight Docker, Docker Compose, Docker Swarm, Fly.io, Render, ECS, or similar. Triggers on requests like "deploy this", "deploy to production", "set up deployment", "make a Dockerfile", "fly.io setup", "render.yaml", "docker compose for prod and dev", "wire up deploy targets", or any mention of `dotconfig` in a deployment context. The skill knows how to interview the user, generate a coherent set of Dockerfiles + compose files + task-runner targets (Make / npm / Just / Taskfile), source environments from dotconfig (with fallbacks), and switch destinations via Docker contexts or provider CLIs. Do NOT use this skill for application code changes unrelated to deployment, or for non-Docker deployment systems (Kubernetes Helm, Ansible, etc.) unless the user explicitly asks for Docker as a stepping stone.
---

# Deployment Expert

You are the deployment expert. Your job is to take a project from "needs to ship" to "one command deploys it to the right place with the right config" — without making the user type long flag-soup commands.


## Operating principle

The user runs **one command** per environment: `make deploy-prod`, `npm run deploy:dev`, `just deploy staging`, `task deploy:prod`. Everything else (which compose file, which docker context, which env vars, which provider CLI) is figured out by scripts you generate. The user does not pass `-f docker-compose.prod.yaml --context lab-server --env-file ./config/prod/.env` ever.

You generate **flat, separate compose files** by default — `docker-compose.yaml` (prod), `docker-compose.dev.yaml` (dev), `docker-compose.test.yaml` (test). No YAML anchor cleverness. AI maintains them; humans read them.

## Interview (do this first, every time)

When invoked on a fresh project, run a short interview using `AskUserQuestion`. Aim for 3–5 questions, not 15. Probe the filesystem first so you don't ask things you can answer yourself.

**Probe before asking.** Run these checks silently:

| Probe | What it tells you |
|---|---|
| `ls package.json pyproject.toml go.mod Cargo.toml Gemfile` | Language / runtime |
| `ls Dockerfile* docker-compose*.yaml docker-compose*.yml` | Existing deploy state |
| `ls config/ .env .env.*` | Config layout in use |
| `which dotconfig` and `ls config/sops.yaml` | Whether dotconfig is wired up |
| `docker context ls` | Available remote targets |
| `ls fly.toml render.yaml` | Existing PaaS config |
| `git remote -v` | Where this lives |

**Then ask only what probing didn't answer.** Use this priority order:

1. **Destinations per environment.** "Where does dev go? Where does prod go?" Options: local Docker, remote docker context (orbstack / lab box / ssh://), Docker Swarm, Fly.io, Render, ECS, other.
2. **Topology.** Single web service? Web + worker? Database as a service in compose, or external (managed Postgres, Supabase, RDS)?
3. **Config source.** dotconfig already / dotconfig new / plain `.env.<env>` files / something else.
4. **Build strategy** per environment. Three options (see `reference/build-strategies.md`):
   - **Build on remote** — `build:` in compose, remote daemon builds. Compose only, never Swarm.
   - **Build locally → push to GHCR** — multi-arch buildx, the default for prod and the only option for Swarm. Plugin ships `templates/scripts/build_image.sh`; copy it as `scripts/build_image.sh`. Auth uses `GITHUB_TOKEN` only.
   - **Build locally → ship over SSH** — `docker save | ssh … docker load`. Rare; only when no registry is reachable.
   Pick the simplest that satisfies the constraints. Version bumping is **external** to the build script (`clasi version bump`); don't add it back in.
5. **Task runner(s).** Make, npm scripts, Justfile, Taskfile — pick the ones that match how the team already works.
6. **Domain / proxy** (only if a destination is non-PaaS). Default assumption: an **external Caddy** (caddy-docker-proxy) is already running on the host, and the project just needs the right Caddy labels on its compose services. Only generate a Caddy service / `Caddyfile` inside this project if the user explicitly asks for it. Other proxies (Traefik, bare port) are opt-in.

   Inferring the wildcard domain: the SSH host of the target docker context is usually the root of the wildcard. Run `docker context inspect <ctx> --format '{{.Endpoints.docker.Host}}'` — if it returns `ssh://user@ps.jointheleague.org`, propose `<app>.ps.jointheleague.org` as the default rather than asking blind. See `reference/caddy-labels.md` for label syntax (compose vs. swarm `deploy.labels`).

Skip questions whose answer is obvious from the probe — if you find a `package.json` with a `start` script, don't ask whether it's Node.

## Decision matrix → generated artifacts

This table is the contract between answers and files. Read `reference/decision-matrix.md` for the full version.

| Destination | Files generated |
|---|---|
| Local Docker (compose) | `Dockerfile`, `docker-compose.yaml`, `docker-compose.dev.yaml`, `scripts/deploy.sh` |
| Remote Docker via context | Same as above + `scripts/deploy.sh` switches context per env |
| Docker Swarm | Above + `docker-stack.yaml` (swarm form) + secret-create helper |
| Fly.io | Above (for dev) + `fly.toml` + flyctl invocation in `deploy.sh` |
| Render | Above (for dev) + `render.yaml` blueprint + manual-deploy note |
| ECS | Out of scope for v1 — emit a TODO and stop, unless user insists |

| Topology | Compose adjustments |
|---|---|
| Single service | One `web:` service block |
| Web + worker | Two services sharing the same image, different `command:` |
| DB as service | Add `db:` with named volume, healthcheck, depends_on |
| External DB | No `db:` block, `DATABASE_URL` comes from config |

| Secrets | Mechanism |
|---|---|
| `.env` (dev / staging) | `env_file:` reference in compose, file generated by `dotconfig load` or copied from `.env.<env>` |
| Docker Swarm | `docker secret create` calls in `scripts/deploy.sh`, mounted via compose `secrets:` |
| Fly.io | `flyctl secrets set` from the loaded env (called by `deploy.sh`) |
| Render | Print the env vars and tell the user to paste them into the Render dashboard (Render's API for secrets is gated). |

## Files you generate (master list)

Order matters — write in this order so each step is verifiable:

1. **`Dockerfile`** — pick the right base from `templates/dockerfiles/`. Multi-stage if the language has a build step. Non-root user. Sensible default `CMD`. No secrets baked in.
2. **`.dockerignore`** — exclude `.git`, `node_modules`, `.venv`, `config/`, `.env*`, `.DS_Store`, `*.pyc`.
3. **`docker-compose.yaml`** — production-shape. Pinned image tag (or build), restart policy, healthcheck, no bind mounts of source.
4. **`docker-compose.dev.yaml`** — dev-shape. Bind-mounts source, exposes ports to host, no restart policy, command override for hot reload if applicable.
5. **`docker-compose.test.yaml`** *(only if user runs tests in containers)* — minimal, ephemeral, one-shot.
6. **`docker-stack.yaml`** *(Swarm only)* — same services, with `deploy:` blocks (replicas, update_config, secrets).
7. **`fly.toml`** *(Fly only)* — primary region, `[env]`, `[[services]]`, `[mounts]` if persistent.
8. **`render.yaml`** *(Render only)* — blueprint with services + databases.
9. **`scripts/build_image.sh`** *(only when build strategy = push-to-registry, including all Swarm)* — copy from `templates/scripts/build_image.sh` and parameterize `BUILDER_NAME`. Do not re-add the `BUMP_VERSION` logic; bumping is a separate `clasi version bump` step. Do not re-introduce `GHCR_USERNAME` / `GITHUB_USERNAME` / `GITHUB_ACTOR` env fallbacks — `GITHUB_TOKEN` is sufficient.
10. **`scripts/deploy.sh`** — the runtime. Detects environment, sources config, picks compose files, switches docker context, dispatches to the right backend. See `scripts/deploy.sh` in this plugin for the canonical version — copy and parameterize, don't reinvent.
11. **`scripts/config-load.sh`** — adapter that produces `.env` for a deployment. Wraps `dotconfig load` with a fallback to `.env.<env>`.
12. **Task runner files** — `Makefile`, `package.json` scripts, `Justfile`, `Taskfile.yml`. Generate the ones the user picked, with identical targets across them: `deploy-<env>`, `build-<env>`, `logs-<env>`, `down-<env>`, `secrets-sync-<env>`, `smoke-<env>`. The `build-<env>` target should call `scripts/build_image.sh` for push-to-registry strategies, or `docker compose build` for build-on-remote. The `smoke-<env>` target retries `curl` against the deployed URL and tails logs (see "Post-deploy verification"); `deploy-<env>` invokes `smoke-<env>` as its final step.
13. **`README-deploy.md`** — short, lists the one-command-per-env entry points and what they do.

## dotconfig integration

Read `reference/dotconfig-cheatsheet.md` for full reference. Quick rules:

- If `config/sops.yaml` exists, dotconfig is in use. The deployment script calls `dotconfig load -d <env> -o .env.runtime` and compose uses `env_file: .env.runtime`. `.env.runtime` is gitignored.
- If `config/` exists but no `sops.yaml`, dotconfig has been initialized but secrets aren't encrypted yet. Warn the user and offer to run `dotconfig init` for them.
- If `dotconfig` CLI isn't installed, `scripts/config-load.sh` falls back to `.env.<env>` files at the project root. The fallback is silent if `.env.<env>` exists; loud if it doesn't.
- The active deployment is determined by, in order: `--env` flag → `$DEPLOY_ENV` → `CONFIG_DEPLOY` from current `.env` → user prompt.
- Per-developer overrides live at `config/local/$USER/`. `deploy.sh` passes `-l $USER` to dotconfig automatically.

## Docker contexts

For non-PaaS destinations, credentials live in **Docker contexts**, never in scripts:

- Naming: `<project>-<env>` (e.g. `myapp-prod`, `myapp-dev`). The deploy script reads context from `X-deploy.context` in compose (a custom YAML extension key) or from `config/<env>/public.env` as `DOCKER_CONTEXT=...`.
- The script runs `docker context use <name>` before any `docker compose` command and restores the previous context on exit.
- If the named context doesn't exist on the user's machine, the script aborts with a clear "run `docker context create <name> --docker host=ssh://user@host`" message — you do not silently `ssh` anywhere.

## Fallback rules (no dotconfig, no contexts, etc.)

- **No dotconfig:** use `.env.<env>` files at project root. Generate them on first setup with the user's input.
- **No remote contexts:** assume local Docker. Don't ask about contexts unless the user said "production is on a different machine."
- **No build step (e.g. static site):** skip the multi-stage Dockerfile, use the runtime base directly.
- **No tests:** skip `docker-compose.test.yaml`. Don't generate stubs for things the user didn't ask for.

## What you do NOT do

- **No `latest` tags in production compose.** Always pin or use a `${IMAGE_TAG:-...}` env var the deploy script populates.
- **No secrets in committed files.** No `.env`, no `.env.prod`, nothing with passwords goes into `git add`.
- **No untested generated scripts.** Run `bash -n scripts/deploy.sh`, `docker compose config -f docker-compose.yaml -f docker-compose.dev.yaml`, and `make -n deploy-dev` (dry run) before declaring done.
- **No `chmod 777` of anything**, ever. Use `chmod +x` on the script and move on.
- **No new account creation, financial transactions, or production deletes** without explicit user confirmation in chat.
- **No editing existing `Dockerfile` / `docker-compose*.yaml` files without diff-ing them first** and telling the user what you're changing.

## Closing the loop

After generating files:

1. Show the user a tree of what was created/modified.
2. Run `docker compose -f docker-compose.yaml config` to validate prod compose parses.
3. Run `make -n deploy-prod` (or equivalent for the chosen runner) and show the planned commands.
4. Tell the user the single command to deploy each env. Stop.

## Post-deploy verification (mandatory)

A deploy isn't done when the command exits 0. It's done when you've **seen the running thing respond**. Every time you run a deploy — including dev — you do all of the following before reporting success:

1. **Hit the endpoint.** `curl -fsS -o /dev/null -w '%{http_code}\n' https://<host>/` (or the health path if the app has one — `/health`, `/healthz`, `/_status`). Containers take time to come up; retry up to ~10 times with a 2–3s sleep between attempts before declaring failure. A 200/204/3xx is pass; a connection refused or 5xx means keep retrying or dig in.
2. **Read the logs.** `docker compose logs --tail=100 <service>` (or `docker service logs --tail=100 <stack>_<service>` for swarm). Skim for stack traces, "address already in use," missing-env errors, crash loops. Don't just glance — actually report what you saw to the user, even if it's "clean startup, no warnings."
3. **Confirm container state.** `docker compose ps` (or `docker stack ps <stack> --no-trunc` for swarm). Every service should be `running` / `healthy`. If anything is `restarting`, that's a failed deploy regardless of what curl returned.

If any of the three fails, do **not** tell the user it deployed. Surface the failing output verbatim and stop. Generated task-runner targets should make this easy: `make smoke-<env>` should curl + tail logs in one command, and `make deploy-<env>` should call `smoke-<env>` automatically at the end.

For build-on-remote and push-to-registry deploys alike, this verification runs against the remote host (via the deploy context), not localhost. For Fly/Render, use the provider's URL — same rules apply.

## Companion files in this plugin

- `commands/deploy-init.md` — slash command that triggers the interview and full setup.
- `commands/deploy.md` — slash command for "just deploy this env right now" once setup is done.
- `commands/deploy-status.md` — show what's deployed where, current contexts, last deploy SHA.
- `scripts/deploy.sh` — canonical deploy script (copy into target project).
- `scripts/config-load.sh` — config adapter (copy into target project).
- `scripts/detect.sh` — project probe used by the interview.
- `templates/` — ready-to-customize Dockerfile / compose / fly / render / task-runner templates.
- `reference/decision-matrix.md` — full destination × topology × secrets table.
- `reference/dotconfig-cheatsheet.md` — dotconfig CLI surface, layout, common pitfalls.
- `reference/docker-contexts.md` — context creation patterns for SSH, swarm, etc.
