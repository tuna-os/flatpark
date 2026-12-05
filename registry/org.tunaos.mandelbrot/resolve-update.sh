#!/usr/bin/env bash
# Update resolver for Mandelbrot: the newest stable `mandelbrot-v*` release of
# tuna-os/gtk-office-suite and its per-arch tarballs of the prebuilt /app tree.
# The repository's "latest" release is the office suite's (`v*`), so the list
# is read and filtered. Prints { "version", "releaseDate", "sources": [...] } on
# stdout; logs go to stderr. FlatPark downloads the URLs and computes
# sha256/size itself.
#
# Both arches must resolve to exactly one asset: a release missing aarch64
# fails rather than silently shipping one arch behind.
set -euo pipefail

repo="tuna-os/gtk-office-suite"

need() { command -v "$1" >/dev/null 2>&1 || { echo "missing command: $1" >&2; exit 1; }; }
need curl; need jq

rels="$(curl -fsSL ${GITHUB_TOKEN:+-H "Authorization: Bearer $GITHUB_TOKEN"} \
        "https://api.github.com/repos/$repo/releases?per_page=100")"
rel="$(jq -c '[.[] | select(.draft == false and .prerelease == false
                      and (.tag_name | startswith("mandelbrot-v")))]
              | sort_by(.published_at) | last // empty' <<<"$rels")"
[ -n "$rel" ] || { echo "no published mandelbrot-v* release" >&2; exit 1; }

version="$(jq -r '.tag_name | sub("^mandelbrot-v";"")' <<<"$rel")"
date="$(jq -r '.published_at' <<<"$rel" | cut -c1-10)"
pick() {
  jq -r --arg n "$1" '[.assets[] | select(.name == $n) | .browser_download_url]
                      | if length == 1 then .[0] else empty end' <<<"$rel"
}
url="$(pick mandelbrot-x86_64.tar.gz)"
url_arm="$(pick mandelbrot-aarch64.tar.gz)"
[ -n "$url" ] && [ -n "$url_arm" ] || { echo "mandelbrot-v$version lacks one tarball per arch" >&2; exit 1; }
echo "resolved mandelbrot $version ($date): $url" >&2

jq -n --arg v "$version" --arg d "$date" --arg u "$url" --arg ua "$url_arm" \
  '{version:$v, releaseDate:$d, sources:[{filename:"mandelbrot.tar.gz", arch:"x86_64", url:$u}, {filename:"mandelbrot.tar.gz", arch:"aarch64", url:$ua}]}'
