# Decision matrix

Full mapping from interview answers → generated artifacts. The `deploy` skill consults this when generating files.

## Destination

| Destination | Deploy mechanism | Files generated | Notes |
|---|---|---|---|
| Local Docker | `docker compose up` on default context | Dockerfile, docker-compose.yaml, docker-compose.dev.yaml, scripts/deploy.sh, config/deploy.config.yaml | Simplest case; no remote auth |
| Remote Docker (context) | `docker context use <ctx>` then `docker compose up` | Same as local + named context in config/deploy.config.yaml | User creates context once with `docker context create <name> --docker host=ssh://user@host` |
| Docker Swarm | `docker stack deploy` against a swarm manager context | Above + docker-stack.yaml, scripts/swarm-secrets.sh | `env_file` doesn't work in swarm — env goes via `environment:` + secrets |
| Fly.io | `flyctl deploy` | Dockerfile + fly.toml; deploy.sh shells out to flyctl | Use `flyctl secrets import` for env-as-secrets |
| Render | git push (Render watches the branch) | Dockerfile + render.yaml | Secrets go in dashboard; `deploy.sh render-prod up` only prints what to set |
| ECS | (out of scope v1) | TODO note | Adds CDK / copilot complexity |

## Topology

| Topology | Compose services | env vars expected |
|---|---|---|
| Single service | `web` | `PORT` |
| Web + worker | `web`, `worker` | `PORT`, plus shared queue url |
| Web + DB-as-service | `web`, `db` | `PORT`, `POSTGRES_*`, `DATABASE_URL=postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@db:5432/${POSTGRES_DB}` |
| Web + worker + DB | all three | as above |
| Web + external DB | `web` only | `DATABASE_URL` from config (no compose db block) |

## Secrets

| Where they live | How they get loaded |
|---|---|
| `config/<env>/secrets.env` (dotconfig+SOPS) | `dotconfig load` → temp `.env.runtime` → compose `--env-file` |
| `.env.<env>` (plain) | `config-load.sh` → temp file → compose `--env-file` |
| Docker Swarm secrets | `swarm-secrets.sh` reads loaded env, creates `<stack>_<KEY>` secrets, compose mounts them at `/run/secrets/<name>` and uses `<KEY>_FILE` envvar pattern |
| Fly secrets | `flyctl secrets import` from loaded env |
| Render | manual paste in dashboard (Render's secrets API is gated) |

## Environments

| Env name | Default purpose | Compose files | Confirms before deploy? |
|---|---|---|---|
| `dev` | local development | `docker-compose.yaml`, `docker-compose.dev.yaml` | no |
| `test` | CI / containerized tests | `docker-compose.yaml`, `docker-compose.test.yaml` | no |
| `staging` | pre-prod | `docker-compose.yaml` (+ overlays as needed) | yes |
| `prod` | production | `docker-compose.yaml` (+ overlays as needed) | yes |

Add more envs by adding entries to `config/deploy.config.yaml`. No new files needed for new envs unless they need different compose overlays.
