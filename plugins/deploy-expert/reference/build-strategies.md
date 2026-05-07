# Build strategies

Three options for getting an image onto the deploy target. Pick one per environment during the interview.

## 1. Build on the remote (compose only)

The remote Docker daemon does the build via `build:` in compose. Simplest possible flow — no registry, no buildx, no local build.

```yaml
# docker-compose.yaml
services:
  web:
    build: .
    image: {{APP_NAME}}:local
```

Then `docker compose up -d --build` against the remote context builds and runs in one step.

**Use when:** plain Docker / Compose deploys to a single remote host, fast iteration matters, image doesn't need to be reused elsewhere.

**Do NOT use for Swarm.** Swarm services require a pullable image — `build:` is silently ignored by `docker stack deploy`. Swarm always needs a registry.

## 2. Build locally, push to a registry (most common)

Build with `docker buildx` locally (multi-arch), push to GHCR, the remote pulls. This is the default for swarm and the right choice for any prod-grade compose deploy too.

The plugin ships `templates/scripts/build_image.sh`. It:

- Derives `IMAGE_REPO` from `git remote get-url origin` → `ghcr.io/<owner>/<repo>`.
- Derives `IMAGE_TAG` from `package.json` / `pyproject.toml` if not set.
- Logs in to `ghcr.io` using `GITHUB_TOKEN` only — username is fetched from the GitHub API.
- Builds `linux/amd64,linux/arm64` via a dedicated buildx builder.
- Tags `:<version>` and `:latest`.

**The script does not bump versions.** Bump externally (e.g. `clasi version bump`) before invoking it. Keeping bump out of the build keeps the script idempotent and CI-safe.

**Auth:** only `GITHUB_TOKEN` is required. The token needs `write:packages` (and `read:user` for username derivation). All the legacy `GHCR_USERNAME` / `GITHUB_USERNAME` / `GITHUB_ACTOR` fallbacks are intentionally gone — if you need a different registry or auth scheme, add it to this one script rather than sprinkling env vars.

**Compose for this mode** uses `image:` only, no `build:`:

```yaml
services:
  web:
    image: ghcr.io/owner/repo:latest
```

The deploy flow becomes: `clasi version bump` → `scripts/build_image.sh` → `make deploy-prod` (which pulls and restarts).

## 3. Build locally, ship over SSH (rare)

Save the image locally and stream it to the remote over SSH:

```
docker save ghcr.io/owner/repo:tag | ssh deploy@host docker load
```

**Use only when** there's no registry available (air-gapped lab box, no GHCR access from the remote). Slower, no multi-arch, no audit trail. If you find yourself doing this, add a `--ssh-load` flag to `build_image.sh` rather than writing a parallel script.

## Quick decision

| Backend | Default strategy |
|---|---|
| Compose, single host, dev/lab | Build on remote |
| Compose, prod | Push to GHCR |
| Swarm | Push to GHCR (mandatory) |
| Fly.io / Render | Provider builds — neither of these strategies applies |
