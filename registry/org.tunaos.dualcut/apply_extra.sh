#!/bin/sh
set -eu

# Runs offline at install time. The download is the prebuilt /app tree that
# Dualcut's own Flatpak CI exports (tuna-os/dualcut), the same files as its
# .flatpak bundle. It is unpacked, never executed; the wrapper runs
# bin/dualcut from it.

[ -f dualcut.tar.gz ] || { echo "missing extra-data: dualcut.tar.gz" >&2; exit 1; }

rm -rf dualcut
mkdir -p dualcut
# --no-same-owner: a system-wide install runs apply_extra as root with every
# capability dropped, so restoring recorded owners would fail.
bsdtar --no-same-owner -xf dualcut.tar.gz -C dualcut

[ -x dualcut/bin/dualcut ]           || { echo "bin/dualcut missing after unpack" >&2; exit 1; }
[ -d dualcut/lib/gstreamer-1.0 ]     || { echo "lib/gstreamer-1.0 missing after unpack" >&2; exit 1; }
[ -d dualcut/share/dualcut ]         || { echo "share/dualcut missing after unpack" >&2; exit 1; }

rm -f dualcut.tar.gz
