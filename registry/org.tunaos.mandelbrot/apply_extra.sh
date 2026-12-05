#!/bin/sh
set -eu

# Runs offline at install time. The download is the prebuilt /app tree that
# Mandelbrot's own Flatpak CI exports (tuna-os/gtk-office-suite,
# publish-mandelbrot.yml), the same files as its .flatpak bundle. It is
# unpacked, never executed; the wrapper runs bin/fractal from it.

[ -f mandelbrot.tar.gz ] || { echo "missing extra-data: mandelbrot.tar.gz" >&2; exit 1; }

rm -rf mandelbrot
mkdir -p mandelbrot
# --no-same-owner: a system-wide install runs apply_extra as root with every
# capability dropped, so restoring recorded owners would fail.
bsdtar --no-same-owner -xf mandelbrot.tar.gz -C mandelbrot

[ -x mandelbrot/bin/fractal ]                    || { echo "bin/fractal missing after unpack" >&2; exit 1; }
[ -f mandelbrot/share/fractal/resources.gresource ] || { echo "share/fractal/resources.gresource missing after unpack" >&2; exit 1; }
[ -d mandelbrot/share/glib-2.0/schemas ]         || { echo "GSettings schemas missing after unpack" >&2; exit 1; }

rm -f mandelbrot.tar.gz
