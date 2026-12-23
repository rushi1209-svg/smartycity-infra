#!/usr/bin/env bash
# Self-contained tests for detect-envs.sh. Builds a throwaway git repo and checks the matrix.
set -euo pipefail
script="$(cd "$(dirname "$0")" && pwd)/detect-envs.sh"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
git init -q . && git config user.email t@t && git config user.name t
mkdir -p envs/nonprod envs/prod envs/draft modules/vpc .github/scripts
touch envs/nonprod/backend.hcl envs/prod/backend.hcl   # envs/draft has no backend.hcl
touch envs/nonprod/main.tf envs/prod/main.tf envs/draft/main.tf modules/vpc/main.tf .terraform-version
git add -A && git commit -q -m base
base=$(git rev-parse HEAD)

fail=0
check() { # name expected actual
  if [ "$2" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: expected $2, got $3"; fail=1; fi
}
change() { echo x >> "$1"; git add -A; git commit -q -m c; }

check "all skips envs without backend.hcl" \
  '{"include":[{"env":"nonprod"},{"env":"prod"}]}' "$("$script" all)"

change envs/prod/main.tf
check "diff selects only the changed env" \
  '{"include":[{"env":"prod"}]}' "$("$script" diff "$base")"

change envs/draft/main.tf
check "diff ignores an env without backend.hcl" \
  '{"include":[{"env":"prod"}]}' "$("$script" diff "$base")"

change modules/vpc/main.tf
check "module change selects every env" \
  '{"include":[{"env":"nonprod"},{"env":"prod"}]}' "$("$script" diff "$base")"

base=$(git rev-parse HEAD)
change .terraform-version
check "terraform version change selects every env" \
  '{"include":[{"env":"nonprod"},{"env":"prod"}]}' "$("$script" diff "$base")"

base=$(git rev-parse HEAD)
change README.md
check "unrelated change selects nothing" '{"include":[]}' "$("$script" diff "$base")"

check "all-zero base falls back to every env" \
  '{"include":[{"env":"nonprod"},{"env":"prod"}]}' "$("$script" diff 0000000000000000000000000000000000000000)"

exit $fail
