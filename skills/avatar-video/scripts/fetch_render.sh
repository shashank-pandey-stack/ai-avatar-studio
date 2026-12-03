#!/usr/bin/env bash
# Download a finished render over HTTPS and verify it is a playable video before keeping it.
# usage: fetch_render.sh URL OUT.mp4
set -euo pipefail
url="${1:-}" out="${2:-}"
[[ "$url" == https://* && -n "$out" ]] || { echo "usage: fetch_render.sh https://… OUT.mp4" >&2; exit 2; }
mkdir -p "$(dirname "$out")"
tmp="$(mktemp "$(dirname "$out")/.download.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
curl -fL --proto '=https' --proto-redir '=https' --retry 3 --max-time 600 --max-filesize 2000000000 -sS -o "$tmp" -- "$url"
vstreams=$(ffprobe -v error -select_streams v -show_entries stream=codec_name -of csv=p=0 -- "$tmp" 2>/dev/null | head -1 || true)
[[ -n "$vstreams" ]] || { echo "downloaded file is not a video ($(file -b "$tmp" | cut -c1-60))" >&2; exit 3; }
mv "$tmp" "$out"; trap - EXIT
ffprobe -v error -show_entries format=duration:stream=codec_type,width,height -of compact -- "$out"
echo "saved $out"
