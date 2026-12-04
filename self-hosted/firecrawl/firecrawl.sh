#!/usr/bin/env bash
# Manage the local self-hosted Firecrawl stack.
# Usage: ./firecrawl.sh up|down|status|logs [service]|smoke
set -euo pipefail

cd "$(dirname "$0")"

compose() { docker compose -f compose.yaml "$@"; }

port() {
  local p=""
  if [[ -f .env ]]; then
    p=$(sed -n 's/^PORT=\([0-9]*\).*/\1/p' .env | tail -n1)
  fi
  echo "${p:-3002}"
}

wait_ready() {
  local url="http://127.0.0.1:$(port)" i
  for i in $(seq 1 90); do
    if curl -fsS -o /dev/null "$url/" 2>/dev/null; then
      echo "Firecrawl API ready at $url"
      return 0
    fi
    sleep 2
  done
  echo "API did not answer at $url within 180 s. Check: ./firecrawl.sh logs api" >&2
  return 1
}

smoke() {
  local url="http://127.0.0.1:$(port)" out
  out=$(curl -fsS -X POST "$url/v2/scrape" \
    -H 'Content-Type: application/json' \
    -d '{"url":"https://example.com","formats":["markdown"]}')
  if printf '%s' "$out" | grep -q 'Example Domain'; then
    echo "smoke: PASS (scraped https://example.com via $url/v2/scrape)"
  else
    echo "smoke: FAIL" >&2
    printf '%s\n' "$out" | head -c 2000 >&2
    return 1
  fi
}

case "${1:-}" in
  up)
    [[ -f .env ]] || cp .env.example .env
    compose up -d
    wait_ready
    ;;
  down) compose down ;;
  status) compose ps ;;
  logs) shift; compose logs -f --tail=200 "$@" ;;
  smoke) smoke ;;
  *)
    echo "Usage: $0 up|down|status|logs [service]|smoke" >&2
    exit 2
    ;;
esac
