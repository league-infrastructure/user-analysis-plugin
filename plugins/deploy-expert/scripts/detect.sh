#!/usr/bin/env bash
# detect.sh — probe the project and emit a small JSON describing what's there.
# Used by /deploy-init to skip questions whose answers are obvious.
#
# Output JSON keys:
#   language        node|python|go|rust|ruby|java|static|unknown
#   has_dockerfile  bool
#   has_compose     bool
#   has_dev_compose bool
#   has_dotconfig   "yes" | "init-only" | "no"
#   has_fly         bool
#   has_render      bool
#   contexts        list of docker context names
#   git_remote      url string

set -euo pipefail

ROOT="${1:-$(pwd)}"
cd "$ROOT"

bool() { [[ -e "$1" ]] && echo true || echo false; }

# language detection
LANG=unknown
[[ -f package.json ]] && LANG=node
[[ -f pyproject.toml || -f requirements.txt ]] && LANG=python
[[ -f go.mod ]] && LANG=go
[[ -f Cargo.toml ]] && LANG=rust
[[ -f Gemfile ]] && LANG=ruby
[[ -f pom.xml || -f build.gradle || -f build.gradle.kts ]] && LANG=java
[[ -f index.html && ! -f package.json ]] && LANG=static

# dotconfig state
if [[ -f config/sops.yaml ]]; then
  DC=yes
elif [[ -d config ]]; then
  DC=init-only
else
  DC=no
fi

# docker contexts
if command -v docker >/dev/null 2>&1; then
  CTXS=$(docker context ls --format '{{.Name}}' 2>/dev/null | tr '\n' ',' | sed 's/,$//')
else
  CTXS=""
fi

GIT_REMOTE=$(git remote get-url origin 2>/dev/null || echo "")

cat <<EOF
{
  "language": "$LANG",
  "has_dockerfile": $(bool Dockerfile),
  "has_compose":    $(bool docker-compose.yaml || bool docker-compose.yml),
  "has_dev_compose": $(bool docker-compose.dev.yaml || bool docker-compose.dev.yml),
  "has_dotconfig":  "$DC",
  "has_fly":        $(bool fly.toml),
  "has_render":     $(bool render.yaml),
  "contexts":       "$CTXS",
  "git_remote":     "$GIT_REMOTE"
}
EOF
