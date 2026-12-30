#!/usr/bin/env bash
# Prints a SHA-256 of the changes in a saved plan. apply.yaml uses it to check that the
# plan made after approval matches the one the approver saw, without uploading the plan
# file (it holds unmasked values, and artifacts of a public repo are downloadable).
#
# Usage, from an initialised env directory: plan-fingerprint.sh <planfile>
set -euo pipefail

plan_json=$(terraform show -json "${1:?usage: plan-fingerprint.sh <planfile>}")

# No-ops and data reads are not changes. Keys and resources are sorted so that the
# same changes always give the same hash.
changes=$(jq -S -c '
  [ .resource_changes[]?
    | select(.change.actions != ["no-op"] and .change.actions != ["read"])
    | { address, deposed,
        actions: .change.actions,
        before: .change.before,
        after: .change.after,
        after_unknown: .change.after_unknown } ]
  | sort_by(.address, .deposed)
' <<<"$plan_json")

printf '%s' "$changes" | sha256sum | cut -d' ' -f1
