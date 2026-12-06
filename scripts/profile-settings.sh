#!/usr/bin/env bash
# Prints the Claude Code settings fragment for the core tier plus any extras named as arguments:
#   scripts/profile-settings.sh                 # core only
#   scripts/profile-settings.sh seo ai-seo      # core + two extras
# Merge the output into a repo's .claude/settings.json or a machine's ~/.claude/settings.json.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROFILES="$ROOT/profiles.json"

command -v jq >/dev/null || { echo "jq is required" >&2; exit 1; }
"$ROOT/scripts/check-profiles.sh" >/dev/null

extras="$(printf '%s\n' "$@" | jq -R . | jq -s 'map(select(length > 0))')"

jq --argjson extras "$extras" '
  ($extras - .extra) as $unknown
  | if ($unknown | length) > 0
    then error("not an extra plugin: \($unknown | join(", "))")
    else . end
  | .marketplace.name as $mk
  | {
      env: (.env // {}),
      extraKnownMarketplaces: { ($mk): { source: .marketplace.source } },
      enabledPlugins: ((.core + $extras) | map({ key: "\(.)@\($mk)", value: true }) | from_entries)
    }' "$PROFILES"
