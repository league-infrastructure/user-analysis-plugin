# dotconfig cheatsheet

`dotconfig` (https://github.com/ericbusboom/dotconfig) is a CLI for managing per-deployment `.env` files in a project, with optional SOPS encryption for the secret half.


You can get detailed instructions for agents with `dotconfig --instructions`


## Layout

```
config/
  sops.yaml                # encryption rules; created by `dotconfig init`
  dev/
    public.env             # non-secret vars, plaintext, committed
    secrets.env            # SOPS-encrypted secrets, committed
  prod/
    public.env
    secrets.env
  test/
    public.env
    secrets.env
  local/
    <username>/            # per-developer overrides
      public.env
      secrets.env          # optional
```

## Install

```
pipx install dotconfig
# or
pip install dotconfig
```

Plus SOPS + age (for the secrets half):

```
brew install sops age            # macOS
# generate an age key and put the path in your shell rc:
age-keygen -o ~/.config/sops/age/keys.txt
export SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt
```

## Common commands

| Command | What it does |
|---|---|
| `dotconfig init` | Scaffold `config/sops.yaml` and an empty deployment dir |
| `dotconfig load -d prod` | Print merged env to stdout |
| `dotconfig load -d prod -o .env` | Write merged env to `.env` |
| `dotconfig load -d prod -l $USER` | Apply per-developer overrides from `config/local/$USER/` |
| `dotconfig save` | Round-trip a `.env` (with `#@dotconfig:` markers) back into source files |
| `dotconfig load -d prod --no-export` | Drop the leading `export ` so output works as `--env-file` input |

## Marker comments

The merged `.env` has section markers so `dotconfig save` knows where each line came from:

```
#@dotconfig: public (prod)
PORT=8080
DATABASE_HOST=db.internal

#@dotconfig: secrets (prod)
DATABASE_PASSWORD=...

#@dotconfig: public-local (eric)
LOG_LEVEL=debug
```

`CONFIG_DEPLOY=prod` and `CONFIG_LOCAL=eric` are also written so the file knows which deployment it represents.

## Pitfalls

- **Editing the merged `.env` directly is fine** — dotconfig save reads the markers and writes back to the right source files. Just don't strip the markers.
- **Don't commit a generated `.env`.** Add it to `.gitignore`. Source files in `config/` are what's committed.
- **SOPS_AGE_KEY_FILE must be set** in any environment that decrypts secrets (developer shells, CI). On a server, the key file gets deployed alongside the app and the env var is set in the systemd unit / docker entrypoint.
- **Per-deployment env files are independent.** Adding `STRIPE_KEY` to dev's secrets does not add it to prod. dotconfig is intentionally not "diff-against-base."
