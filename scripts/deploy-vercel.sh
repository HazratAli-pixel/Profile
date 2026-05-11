#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'EOF'
Usage:
  bash ./scripts/deploy-vercel.sh [preview|prod] [extra vercel args...]

Examples:
  bash ./scripts/deploy-vercel.sh
  bash ./scripts/deploy-vercel.sh prod
  bash ./scripts/deploy-vercel.sh preview --logs

Environment variables:
  VERCEL_SCOPE      Override the Vercel scope/team slug.
  VERCEL_NPX_CACHE  Override the npx cache directory.
EOF
}

mode="preview"

if [[ $# -gt 0 ]]; then
  case "$1" in
    preview)
      shift
      ;;
    prod|production)
      mode="prod"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
  esac
fi

root_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
scope="${VERCEL_SCOPE:-hazratalipixels-projects}"
cache_dir="${VERCEL_NPX_CACHE:-/tmp/vercel-npx-cache}"

cd "$root_dir"

cmd=(
  npx
  --yes
  --cache
  "$cache_dir"
  vercel@latest
  deploy
  --yes
  --scope
  "$scope"
)

if [[ "$mode" == "prod" ]]; then
  cmd+=(--prod)
fi

if [[ $# -gt 0 ]]; then
  cmd+=("$@")
fi

printf 'Running:'
printf ' %q' "${cmd[@]}"
printf '\n'

"${cmd[@]}"
