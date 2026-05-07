# Docker contexts cheatsheet

A Docker context is a named connection to a Docker daemon. Switch the daemon `docker` talks to without changing flags everywhere:

```
docker context create lab-prod --docker host=ssh://eric@lab.example.com
docker context use lab-prod
docker compose up -d        # runs on lab.example.com
docker context use default  # back to local
```

## Why deploy-expert uses contexts

- Credentials live in your SSH config / agent, not in the project.
- A repo can be deployed to multiple machines just by naming a different context per environment in `config/deploy.config.yaml`.
- Same compose files work locally and remote; only the context changes.

## Common patterns

| Use case | Command |
|---|---|
| Remote VM via SSH | `docker context create vm --docker host=ssh://user@host` |
| Remote daemon via TCP+TLS | `docker context create tcp --docker "host=tcp://host:2376,ca=ca.pem,cert=cert.pem,key=key.pem"` |
| Swarm manager | Same as remote VM, but the daemon happens to be a swarm manager |
| OrbStack (macOS) | OrbStack provides its own context automatically (`orbstack`) |

## Pitfalls

- `docker compose` with a remote context still **builds locally and pushes the image** unless you use `image:` (no `build:`) referencing a registry. For remote production, the typical flow is: build locally → push to registry → `docker compose up` pulls remotely.
- `docker context use` is process-wide. The deploy script saves the previous context and restores it on exit so it doesn't leave your shell pointing at prod.
- Some compose features (e.g., `extends`) behave subtly differently when the daemon is remote. Stick to overlay files and explicit env, which always work.
