#!/usr/bin/env bash
# Side-by-side likeness check: real photo | generated sheet, both scaled to the same height.
# usage: compare.sh PHOTO SHEET OUT.jpg [--crop-third] [--height 900]
#   --crop-third  show only the sheet's left third (the face close-up panel)
set -euo pipefail
photo="${1:-}" sheet="${2:-}" out="${3:-}"; shift $(( $# < 3 ? $# : 3 ))
h=900 crop=""
while [[ $# -gt 0 ]]; do case "$1" in
  --crop-third) crop="crop=iw/3:ih:0:0,"; shift;;
  --height) h="$2"; shift 2;;
  *) echo "unknown arg: $1" >&2; exit 2;; esac; done
[[ -f "$photo" && -f "$sheet" && -n "$out" ]] || { echo "usage: compare.sh PHOTO SHEET OUT.jpg [--crop-third] [--height N]" >&2; exit 2; }
mkdir -p "$(dirname "$out")"
ffmpeg -v error -y -i "$photo" -i "$sheet" -filter_complex \
  "[0:v]scale=-2:${h},setsar=1[a];[1:v]${crop}scale=-2:${h},setsar=1[b];[a][b]hstack=inputs=2" \
  -frames:v 1 -update 1 -q:v 3 "$out"
echo "wrote $out"
