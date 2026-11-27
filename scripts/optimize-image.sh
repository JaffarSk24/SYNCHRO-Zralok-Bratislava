#!/bin/sh
# Encode one photo for the site as a small WebP sized for where it is shown.
#
#   scripts/optimize-image.sh <kind> <input> <output.webp>
#
# kind:
#   gallery  masonry tile (2-4 columns, at most ~290 CSS px wide): width <= 640, aspect kept
#   tile     3:4 card (camp carousel, camp recap; 185-250 CSS px wide): centre crop to 3:4, 600x800
#   avatar   round coach photo (56 CSS px): centre crop to a square, 192x192
#
# The display sizes above times the screen density (2x desktop, 3x phones) give the
# pixel sizes; anything larger only costs download time. Quality 72 with sharp RGB->YUV
# is visually identical to the source at these sizes. Metadata is stripped.
# Needs ImageMagick (magick) and cwebp (brew install imagemagick webp).
set -eu

kind=$1; in=$2; out=$3
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

case "$kind" in
  gallery) magick "$in" -auto-orient -resize '640x>' -strip "$tmp/a.png" ;;
  tile)    magick "$in" -auto-orient -gravity center -crop '3:4' +repage -resize '600x800>' -strip "$tmp/a.png" ;;
  avatar)  magick "$in" -auto-orient -gravity center -crop '1:1' +repage -resize '192x192>' -strip "$tmp/a.png" ;;
  *) echo "unknown kind: $kind" >&2; exit 2 ;;
esac

cwebp -quiet -q 72 -m 6 -sharp_yuv -metadata none "$tmp/a.png" -o "$out"
