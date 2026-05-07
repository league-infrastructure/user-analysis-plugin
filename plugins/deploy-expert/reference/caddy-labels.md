# Caddy labels (external Caddy proxy)

Default assumption: there's already a Caddy reverse proxy running on the host, watching the Docker socket via `caddy-docker-proxy`. The project's compose services just need labels — no `caddy:` service, no `Caddyfile` in this repo.

## Compose (non-swarm)

Labels go directly on the service:

```yaml
services:
  web:
    image: ...
    labels:
      caddy: example-flask.do.jointheleague.org
      caddy.reverse_proxy: "{{upstreams 8000}}"
```

- `caddy:` — the public hostname. Caddy obtains a TLS cert for it automatically.
- `caddy.reverse_proxy: "{{upstreams 8000}}"` — Caddy templates the container's own internal IP and proxies to its port 8000 (whatever your app listens on inside the container). Do **not** use `host.docker.internal` or the published host port.

## Swarm

In swarm mode, top-level service `labels:` are container labels. Caddy reads **service** labels, which live under `deploy.labels`:

```yaml
services:
  web:
    image: ...
    deploy:
      labels:
        caddy: example-flask.do.jointheleague.org
        caddy.reverse_proxy: "{{upstreams 8000}}"
```

This is a frequent gotcha — labels in the wrong block are silently ignored.

## Wildcard domain

The hostname is almost always `<app-slug>.<wildcard-domain>`. Examples:

| Wildcard domain | Sample host |
|---|---|
| `do.jointheleague.org` | `example-flask.do.jointheleague.org` |
| `ps.jointheleague.org` | `example-flask.ps.jointheleague.org` |

### Inferring the wildcard from the docker context

The SSH host of the target Docker context is usually the **root** of the wildcard domain. Probe it before asking:

```
docker context inspect <ctx> --format '{{.Endpoints.docker.Host}}'
# ssh://deploy@ps.jointheleague.org  →  wildcard is ps.jointheleague.org
```

Offer that as the default in the interview question rather than asking blind:

> "Looks like context `lab-prod` points at `ps.jointheleague.org`. Use `<app>.ps.jointheleague.org` as the public hostname? (Y / different)"

## Extras (only when asked)

- Basic auth: `caddy.basic_auth.<user>: <bcrypt-hash>`
- Multiple hosts: `caddy: a.example.com, b.example.com`
- Path routing: `caddy.@api.path: /api/*` + `caddy.reverse_proxy: @api {{upstreams 8000}}`
