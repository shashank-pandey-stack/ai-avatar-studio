#!/usr/bin/env bash
# Trim, optionally lay a music bed under the generated audio, and export H.264/AAC at 1080p.
# usage: finish.sh --in RAW --out OUT.mp4 [--trim-start S] [--trim-end S] [--music FILE] [--music-db -18] [--vertical]
set -euo pipefail
in="" out="" ts=0 te=0 music="" mdb=-18 vertical=0
while [[ $# -gt 0 ]]; do case "$1" in
  --in) in="$2"; shift 2;; --out) out="$2"; shift 2;;
  --trim-start) ts="$2"; shift 2;; --trim-end) te="$2"; shift 2;;
  --music) music="$2"; shift 2;; --music-db) mdb="$2"; shift 2;;
  --vertical) vertical=1; shift;;
  *) echo "unknown arg: $1" >&2; exit 2;; esac; done
[[ -f "$in" && -n "$out" ]] || { echo "need --in (existing file) and --out" >&2; exit 2; }
[[ -z "$music" || -f "$music" ]] || { echo "music file not found: $music" >&2; exit 2; }
dur=$(ffprobe -v error -show_entries format=duration -of default=nw=1:nk=1 -- "$in")
len=$(awk -v d="$dur" -v a="$ts" -v b="$te" 'BEGIN{l=d-a-b; if(l<=0){exit 1} printf "%.3f", l}') \
  || { echo "trim removes the whole clip (duration ${dur}s)" >&2; exit 2; }
if [[ $vertical -eq 1 ]]; then W=1080 H=1920; else W=1920 H=1080; fi
vf="scale=${W}:${H}:force_original_aspect_ratio=decrease,pad=${W}:${H}:(ow-iw)/2:(oh-ih)/2,setsar=1"
has_audio=$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 -- "$in" | head -1)
mkdir -p "$(dirname "$out")"
args=(-v error -y -ss "$ts" -t "$len" -i "$in")
if [[ -n "$music" ]]; then
  args+=(-stream_loop -1 -i "$music")
  fade_st=$(awk -v l="$len" 'BEGIN{s=l-1.5; if(s<0)s=0; printf "%.3f", s}')
  if [[ -n "$has_audio" ]]; then
    fc="[0:v]${vf}[v];[1:a]volume=${mdb}dB,afade=t=out:st=${fade_st}:d=1.5[m];[0:a][m]amix=inputs=2:duration=first:normalize=0[a]"
  else
    fc="[0:v]${vf}[v];[1:a]volume=${mdb}dB,afade=t=out:st=${fade_st}:d=1.5[a]"
  fi
  args+=(-filter_complex "$fc" -map "[v]" -map "[a]" -t "$len")
else
  args+=(-vf "$vf" -map 0:v:0)
  [[ -n "$has_audio" ]] && args+=(-map 0:a:0)
fi
args+=(-c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart -- "$out")
ffmpeg "${args[@]}"
ffprobe -v error -show_entries format=duration:stream=codec_type,width,height -of compact -- "$out"
echo "wrote $out"
