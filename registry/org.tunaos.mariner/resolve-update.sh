#!/usr/bin/env bash
# Update resolver for Mariner: the latest stable GitHub release of
# tuna-os/mariner and its per-arch tarballs of the prebuilt /app tree.
# Prints { "version", "releaseDate", "sources": [...] } on stdout; logs go to
# stderr. FlatPark downloads the URLs and computes the sha256/size itself.
#
# Both arches must resolve to exactly one asset: a release missing aarch64
# fails rather than silently shipping one arch behind.
set -euo pipefail

repo="tuna-os/mariner"

need() { command -v "$1" >/dev/null 2>&1 || { echo "missing command: $1" >&2; exit 1; }; }
need curl; need jq

rel="$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
        "https://api.github.com/repos/$repo/releases/latest")"

version="$(jq -r '.tag_name | sub("^v";"")' <<<"$rel")"
date="$(jq -r '.published_at' <<<"$rel" | cut -c1-10)"
pick() {
  jq -r --arg n "$1" '[.assets[] | select(.name == $n) | .browser_download_url]
                      | if length == 1 then .[0] else empty end' <<<"$rel"
}
url="$(pick mariner-x86_64.tar.gz)"
url_arm="$(pick mariner-aarch64.tar.gz)"
[ -n "$version" ] && [ -n "$date" ] && [ -n "$url" ] && [ -n "$url_arm" ] ||
  { echo "failed to resolve a mariner release with both tarballs" >&2; exit 1; }
echo "resolved mariner $version ($date): $url" >&2

jq -n --arg v "$version" --arg d "$date" --arg u "$url" --arg ua "$url_arm" \
  '{version:$v, releaseDate:$d, sources:[{filename:"mariner.tar.gz", arch:"x86_64", url:$u}, {filename:"mariner.tar.gz", arch:"aarch64", url:$ua}]}'
