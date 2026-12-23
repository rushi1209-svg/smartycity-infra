#!/usr/bin/env bash
# Prints a GitHub matrix JSON of environments to process.
#   detect-envs.sh all            -> every env under envs/
#   detect-envs.sh diff <base>    -> envs whose files changed since <base>
# An env is only included if envs/<env>/backend.hcl exists.
set -euo pipefail
mode="${1:-all}"; base="${2:-}"
envs=$(for d in envs/*/; do [ -f "${d}backend.hcl" ] && basename "$d"; done)
if [ "$mode" = "diff" ] && [ -n "$base" ] && ! [[ "$base" =~ ^0+$ ]]; then
  changed=$(git diff --name-only "$base"...HEAD)
  if echo "$changed" | grep -qE '^(\.terraform-version|modules/|\.github/(actions|scripts)/)'; then
    : # shared tooling or shared modules changed -> every env is affected
  else
    envs=$(for e in $envs; do echo "$changed" | grep -q "^envs/$e/" && echo "$e"; done || true)
  fi
fi
printf '%s\n' $envs | jq -R . | jq -sc '{include: [.[] | select(length>0) | {env: .}]}'
