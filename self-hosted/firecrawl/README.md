# Self-hosted Firecrawl

A local [Firecrawl](https://github.com/firecrawl/firecrawl) API for agents: scrape, crawl, map and search, without a cloud account or credits.

Nothing from Firecrawl is copied here. `compose.yaml` runs Firecrawl's prebuilt images from `ghcr.io`, pinned by digest to release **v2.11.891**. Upstream code is AGPL-3.0.

## Requirements

- Docker with Compose v2. Docker Desktop on macOS works (arm64 and amd64 images are published).
- About 1.5 GB of RAM at idle (measured: API 950 MB, Playwright 235 MB, the rest under 250 MB). Crawls use more; the compose file caps the API at 8 GB and Playwright at 4 GB.
- A start from stopped containers took 25 s. The first start also pulls the images.

## Start and stop

```bash
cd self-hosted/firecrawl
./firecrawl.sh up       # creates .env from .env.example on first run, waits until the API answers
./firecrawl.sh smoke    # scrapes https://example.com and checks the result
./firecrawl.sh status
./firecrawl.sh logs api
./firecrawl.sh down
```

The API listens on `http://127.0.0.1:3002`. Change the port with `PORT` in `.env`.

## Call the API

No API key is needed.

```bash
# Scrape one page to markdown
curl -s -X POST http://127.0.0.1:3002/v2/scrape \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://example.com","formats":["markdown"]}'

# List the URLs of a site
curl -s -X POST http://127.0.0.1:3002/v2/map \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://docs.firecrawl.dev","limit":50}'

# Crawl: start a job, then poll it
curl -s -X POST http://127.0.0.1:3002/v2/crawl \
  -H 'Content-Type: application/json' \
  -d '{"url":"https://docs.firecrawl.dev","limit":20}'
curl -s http://127.0.0.1:3002/v2/crawl/<id>

# Web search
curl -s -X POST http://127.0.0.1:3002/v2/search \
  -H 'Content-Type: application/json' \
  -d '{"query":"firecrawl self host","limit":5}'
```

JavaScript SDK. Any string works as the key:

```ts
import Firecrawl from "@mendable/firecrawl-js";
const app = new Firecrawl({ apiKey: "local", apiUrl: "http://127.0.0.1:3002" });
const doc = await app.scrape("https://example.com", { formats: ["markdown"] });
```

Python: do not use the `firecrawl-py` SDK. Every 4.x release tested (4.3.0 to 4.60.0) adds `maxAge` and `storeInCache` to each scrape, and the self-hosted API rejects both with `Unrecognized key in body`. Call the REST API directly:

```python
import httpx
r = httpx.post("http://127.0.0.1:3002/v2/scrape",
               json={"url": "https://example.com", "formats": ["markdown"]}, timeout=120)
r.raise_for_status()
markdown = r.json()["data"]["markdown"]
```

Full endpoint reference: <https://docs.firecrawl.dev/api-reference>. The self-hosted API answers the same `/v2/*` routes.

## Use from Claude Code (MCP)

Register the Firecrawl MCP server against the local API, for one user on this machine:

```bash
claude mcp add --scope user firecrawl \
  -e FIRECRAWL_API_URL=http://127.0.0.1:3002 \
  -- npx -y firecrawl-mcp@3.42.0
```

Or per project, in `.mcp.json`:

```json
{
  "mcpServers": {
    "firecrawl": {
      "command": "npx",
      "args": ["-y", "firecrawl-mcp@3.42.0"],
      "env": { "FIRECRAWL_API_URL": "http://127.0.0.1:3002" }
    }
  }
}
```

The agent then gets `firecrawl_scrape`, `firecrawl_map`, `firecrawl_crawl`, `firecrawl_search` and the other tools. The stack must be running; the MCP server does not start it.

Firecrawl's agent skills (`firecrawl/skills`) and CLI also take a custom API URL. See [connect the CLI to self-hosted Firecrawl](https://docs.firecrawl.dev/sdks/cli#connect-the-cli-to-self-hosted-firecrawl).

## What works without extra setup

Tested on 2026-12-03 on macOS arm64, Docker 29.8.2, at v2.11.891:

| Feature | Result |
| --- | --- |
| `/v2/scrape` with markdown | Works |
| `/v2/map` | Works |
| `/v2/crawl` and status polling | Works |
| `/v2/search` | Works, with no SearXNG configured |
| `firecrawl-mcp@3.42.0` `firecrawl_scrape` | Works over stdio with `FIRECRAWL_API_URL` set |
| `@mendable/firecrawl-js@4.58.0` `scrape` | Works |
| `firecrawl-py` 4.3.0 to 4.60.0 `scrape` | Fails: sends `maxAge` and `storeInCache`, which the self-hosted API rejects |
| `maxAge`, `storeInCache` (scrape cache) | Rejected with `BAD_REQUEST`. The cache is cloud-only |
| `json` format, prompts, `/v2/extract` | Fails with `UNKNOWN_ERROR` until an LLM is set in `.env` |

## Differences from the hosted API

- **Anti-bot.** Firecrawl's Fire-engine (proxies, stealth browser) is cloud-only. This stack uses Playwright with a plain fetch fallback. Sites behind Cloudflare challenges or heavy bot protection fail more often. Set `PROXY_*` in `.env` to route through your own proxy.
- **AI features** need a model. Set `OPENAI_API_KEY`, an OpenAI-compatible `OPENAI_BASE_URL` with `MODEL_NAME`, or `OLLAMA_BASE_URL`. Ollama on the host is reachable as `host.docker.internal`.
- **No authentication.** The API accepts every request. It is published on `127.0.0.1` only. Do not publish it on another interface without adding auth and TLS in front.
- **No persistence.** Redis, RabbitMQ and Postgres hold only queue state and have no volumes. `down` drops crawl history. Results come back in the response; store what you need.
- **No usage limits or credits.** Throughput is set by `NUM_WORKERS_PER_QUEUE`, `CRAWL_CONCURRENT_REQUESTS`, `MAX_CONCURRENT_JOBS` and `BROWSER_POOL_SIZE`.

## Update the pin

```bash
./update-pin.sh            # newest release tag
./update-pin.sh 2.11.900   # a specific release
```

The script resolves the image digests on `ghcr.io` and rewrites `compose.yaml`. Then:

1. Compare upstream's `docker-compose.yaml` at the new tag with `compose.yaml`. New services or variables must be copied by hand. The script prints the link.
2. Run `./firecrawl.sh up && ./firecrawl.sh smoke`.
3. Update the version and test date in this README, then commit.

Only the API image has release tags. `playwright-service` and `nuq-postgres` publish `latest` only, so the script pins whatever `latest` is on the day it runs.

## Files

| File | Purpose |
| --- | --- |
| `compose.yaml` | The stack. Derived from upstream; the header lists every change. |
| `.env.example` | Optional settings. Copied to `.env` (git-ignored) on first `up`. |
| `firecrawl.sh` | `up`, `down`, `status`, `logs`, `smoke`. |
| `update-pin.sh` | Repins the images to a release. |
