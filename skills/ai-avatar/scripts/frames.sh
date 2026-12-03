#!/usr/bin/env bash
# Grid of evenly spaced frames from a screen-test clip, for checking the face in motion.
# usage: frames.sh CLIP.mp4 OUT.jpg [count=9]
set -euo pipefail
clip="${1:-}" out="${2:-}" n="${3:-9}"
[[ -f "$clip" && -n "$out" ]] || { echo "usage: frames.sh CLIP OUT.jpg [count]" >&2; exit 2; }
dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 "$clip")
cols=3; rows=$(( (n + cols - 1) / cols ))
rate=$(awk -v n="$n" -v d="$dur" 'BEGIN{printf "%.6f", n/d}')
mkdir -p "$(dirname "$out")"
ffmpeg -v error -y -i "$clip" -vf "fps=${rate},scale=640:-2,tile=${cols}x${rows}" -frames:v 1 -update 1 -q:v 3 "$out"
echo "wrote $out (${n} frames over ${dur}s)"
