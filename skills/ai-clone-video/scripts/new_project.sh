#!/usr/bin/env bash
# Scaffold videos/<slug>/ for the ai-clone-video pipeline.
set -euo pipefail
slug="${1:-}"
if [[ ! "$slug" =~ ^[a-z0-9][a-z0-9-]{0,62}$ ]]; then
  echo "usage: new_project.sh <slug>   (lowercase letters, digits, hyphens)" >&2; exit 2
fi
# Project root: $CLAUDE_PROJECT_DIR, else the current directory (run from your project folder).
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
case "$proj" in */.claude/plugins/*|*/.claude/skills*) echo "run this from your project folder, not from inside the skills or plugin folder ($proj)" >&2; exit 2;; esac
root="$proj/videos/$slug"
if [[ -e "$root/status.md" ]]; then
  echo "exists: $root (resume from status.md)"; cat "$root/status.md"; exit 0
fi
mkdir -p "$root"/{refs/character,refs/location,refs/audio,refs/motion,renders,final}
cat > "$root/status.md" <<MD
# $slug: pipeline status
Created: $(date +%Y-%m-%d)
Legend: [ ] todo · [~] drafted (note what is missing) · [x] accepted, assets exist

- [ ] 1 story.md
- [ ] 2 beatmap.md
- [ ] 3 character.md + refs/character/sheet.*
- [ ] 4 location.md + refs/location/sheet-a.* (one per location)
- [ ] 5 dialogue.md + refs/audio/*
- [ ] 6 prompt.md
- [ ] 7 renders/take-*.mp4
- [ ] 8 generation-log.md (accepted take: —)
- [ ] 9 final/$slug.mp4
MD
echo "created: $root"
