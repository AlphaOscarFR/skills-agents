#!/usr/bin/env bash
# Repin compose.yaml to a Firecrawl release: resolves image digests on ghcr.io.
# Usage: ./update-pin.sh [version]   (default: newest vX.Y.Z tag on firecrawl/firecrawl)
# Needs: gh, curl, python3. Review the diff, then commit.
set -euo pipefail

cd "$(dirname "$0")"

version="${1:-}"
if [[ -z "$version" ]]; then
  version=$(gh api 'repos/firecrawl/firecrawl/tags?per_page=1' --jq '.[0].name')
fi
version="${version#v}"

accept='application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json'

digest() {
  local image="$1" tag="$2" token d
  token=$(curl -fsS "https://ghcr.io/token?scope=repository:firecrawl/${image}:pull" |
    python3 -I -c 'import sys, json; print(json.load(sys.stdin)["token"])')
  d=$(curl -fsSI -H "Authorization: Bearer $token" -H "Accept: $accept" \
    "https://ghcr.io/v2/firecrawl/${image}/manifests/${tag}" |
    tr -d '\r' | awk -F': ' 'tolower($1)=="docker-content-digest"{print $2}')
  [[ "$d" == sha256:* ]] || { echo "no digest for ${image}:${tag}" >&2; exit 1; }
  echo "$d"
}

# The API image is tagged per release. The helper images only publish "latest".
api=$(digest firecrawl "$version")
pw=$(digest playwright-service latest)
pg=$(digest nuq-postgres latest)

python3 -I - "$version" "$api" "$pw" "$pg" <<'PY'
import re, sys
version, api, pw, pg = sys.argv[1:]
path = "compose.yaml"
src = open(path).read()
out = src
out = re.sub(r"(# firecrawl-version: )\S+", r"\g<1>" + version, out)
out = re.sub(r"(# Derived from upstream docker-compose.yaml at tag )v\S+", r"\g<1>v" + version, out)
out = re.sub(r"(blob/)v[^/]+(/docker-compose.yaml)", r"\g<1>v" + version + r"\2", out)
for image, d in (("firecrawl", api), ("playwright-service", pw), ("nuq-postgres", pg)):
    out, n = re.subn(rf"(ghcr\.io/firecrawl/{image}@)sha256:[0-9a-f]{{64}}", r"\g<1>" + d, out)
    if n != 1:
        sys.exit(f"expected one {image} image line in {path}, found {n}")
if out != src:
    open(path, "w").write(out)
PY

echo "firecrawl         $version  $api"
echo "playwright-service latest  $pw"
echo "nuq-postgres       latest  $pg"
echo
echo "Upstream compose may have changed. Compare before committing:"
echo "  https://github.com/firecrawl/firecrawl/blob/v${version}/docker-compose.yaml"
git --no-pager diff --stat -- compose.yaml || true
