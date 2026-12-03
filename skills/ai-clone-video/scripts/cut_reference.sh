#!/usr/bin/env bash
# Cut a short, silent motion-reference clip from footage the user supplies (and has rights to use).
# usage: cut_reference.sh --in SRC --start SS --end SS --out refs/motion/name.mp4 [--height 720]
set -euo pipefail
in="" start="" end="" out="" height=720
while [[ $# -gt 0 ]]; do case "$1" in
  --in) in="$2"; shift 2;; --start) start="$2"; shift 2;; --end) end="$2"; shift 2;;
  --out) out="$2"; shift 2;; --height) height="$2"; shift 2;;
  *) echo "unknown arg: $1" >&2; exit 2;; esac; done
[[ -f "$in" && -n "$start" && -n "$end" && -n "$out" ]] || { echo "need --in (existing file) --start --end --out" >&2; exit 2; }
mkdir -p "$(dirname "$out")"
ffmpeg -v error -y -ss "$start" -to "$end" -i "$in" -an \
  -vf "scale=-2:${height}" -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p -movflags +faststart -- "$out"
dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 -- "$out")
echo "wrote $out (${dur}s, no audio)"
