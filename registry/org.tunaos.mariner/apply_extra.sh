#!/bin/sh
set -eu

# Runs offline at install time. The download is the prebuilt /app tree that
# Mariner's own Flatpak CI exports (tuna-os/mariner), the same files as its
# .flatpak bundle. It is unpacked, never executed; the wrapper runs the app
# with the tree's own Node.js.

[ -f mariner.tar.gz ] || { echo "missing extra-data: mariner.tar.gz" >&2; exit 1; }

rm -rf mariner
mkdir -p mariner
# --no-same-owner: a system-wide install runs apply_extra as root with every
# capability dropped, so restoring recorded owners would fail.
bsdtar --no-same-owner -xf mariner.tar.gz -C mariner

[ -x mariner/nodejs/bin/node ]                                      || { echo "nodejs/bin/node missing after unpack" >&2; exit 1; }
[ -f mariner/mariner/src/main.ts ]                                  || { echo "mariner/src/main.ts missing after unpack" >&2; exit 1; }
[ -f mariner/mariner/node_modules/node-gtk/lib/esm/register.mjs ]   || { echo "node-gtk missing after unpack" >&2; exit 1; }

rm -f mariner.tar.gz
