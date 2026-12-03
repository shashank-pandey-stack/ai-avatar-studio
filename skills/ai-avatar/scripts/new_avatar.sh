#!/usr/bin/env bash
# Scaffold avatars/<name>/ at the project root for the ai-avatar skill.
set -euo pipefail
name="${1:-}"
if [[ ! "$name" =~ ^[a-z0-9][a-z0-9-]{0,62}$ ]]; then
  echo "usage: new_avatar.sh <name>   (lowercase letters, digits, hyphens)" >&2; exit 2
fi
# Project root: $CLAUDE_PROJECT_DIR, else the current directory (run from your project folder).
proj="${CLAUDE_PROJECT_DIR:-$PWD}"
case "$proj" in */.claude/plugins/*|*/.claude/skills*) echo "run this from your project folder, not from inside the skills or plugin folder ($proj)" >&2; exit 2;; esac
root="$proj/avatars/$name"
if [[ -e "$root/avatar.md" ]]; then
  echo "exists: $root/avatar.md (resume from its Status section)"; exit 0
fi
mkdir -p "$root"/{photos,sheets,tests,checks}
cat > "$root/avatar.md" <<MD
# Avatar: $name
Created: $(date +%Y-%m-%d)

## Status
- [ ] 1 photos (photos/)
- [ ] 2 traits + identity lock confirmed by user
- [ ] 3 signature outfit
- [ ] 4 core sheet generated (sheets/sheet-v*.png)
- [ ] 5 likeness approved → sheets/sheet.png (version: —)
- [ ] 6 extended sheet (optional)
- [ ] 7 screen test (optional)
- [ ] 8 kit packaged

## How to use this avatar
1. Attach \`sheets/sheet.png\` as the first image reference (@img1). Add \`sheets/sheet-extended.png\` for close-ups and head turns.
2. Paste the identity lock below into the video prompt.
3. Describe the scene, the camera and the dialogue.

## Identity lock
<pending>

## Traits
<pending>

## Distinctive marks
<pending>

## Signature outfit
<pending>

## Known weak spots
<pending: from the screen test>

## Files
- photos/: real reference photos (sensitive; not shared by default)
- sheets/sheet.png: approved core sheet
- sheets/sheet-extended.png: optional head and expression sheet

## History
| Date | Version | Model | Change | Verdict |
|---|---|---|---|---|

## Manual run
<only used when no generation tool is connected>
MD
echo "created: $root"
