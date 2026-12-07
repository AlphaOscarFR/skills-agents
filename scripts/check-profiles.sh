#!/usr/bin/env bash
# Fails unless every plugin in marketplace.json is in exactly one tier of profiles.json,
# and every name in profiles.json is a catalog plugin.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
MANIFEST="$ROOT/.claude-plugin/marketplace.json"
PROFILES="$ROOT/profiles.json"

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }

problems="$(jq -rn --slurpfile m "$MANIFEST" --slurpfile p "$PROFILES" '
  ($m[0].plugins | map(.name)) as $catalog
  | ($p[0].core + $p[0].extra) as $tiered
  | [
      ($tiered | group_by(.)[] | select(length > 1) | "listed more than once: \(.[0])"),
      ($tiered[] | select(. as $n | $catalog | index($n) | not) | "not in the catalog: \(.)"),
      ($catalog[] | select(. as $n | $tiered | index($n) | not) | "in no tier: \(.)"),
      (($p[0].env // {}) | keys[] | select(. as $k | ($p[0].envReasons // {}) | has($k) | not)
        | "env \(.) has no entry in envReasons"),
      ($m[0].plugins[] | select((.source.url // "") | test("^https://github\\.com/[^/]+/[^/]+\\.git$") | not)
        | "source of \(.name) is not an https://github.com/<owner>/<repo>.git URL (shorthand clones over SSH)"),
      ($m[0].plugins[] | select((.source.sha // "") | test("^[0-9a-f]{40}$") | not) | "\(.name) has no 40-hex sha pin"),
      (if $p[0].marketplace.name != $m[0].name
       then "marketplace name \($p[0].marketplace.name) != \($m[0].name)" else empty end)
    ]
  | .[]')"

if [[ -n "$problems" ]]; then
  printf '%s\n' "$problems" >&2
  exit 1
fi
echo "profiles.json: $(jq '.core | length' "$PROFILES") core, $(jq '.extra | length' "$PROFILES") extra, all catalog plugins covered."
