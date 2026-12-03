---
name: avatar-video
description: Turn a plain description into a finished video of the user's AI avatar, rendered on Artlist (Seedance 2.5) through its MCP, downloaded, exported and handed back as an MP4. Claude writes the shot plan and prompt itself, asks once before spending credits, renders, checks the result and returns the file. Use this whenever the user describes a scene or clip they want their avatar or clone in, says things like "make a video of me…", "render this with Artlist", "my avatar saying…", "give me the video", or passes a script or brief from another workflow and wants the rendered clip back, even if they don't name the skill.
---

# Avatar video: describe it, get the MP4

> **Paths.** `<skills>` below means the folder that holds this skill's folder (the parent of the skill's base directory, shown when the skill loads). Run every command from the user's project root; outputs go there, never inside the skills folder.

The user describes what they want, sometimes as a brief or script from their own workflow on another machine, and expects **a rendered video file back**, not a plan to run by hand. So work autonomously: fill gaps with sensible defaults, keep questions to the one that matters (spending credits), and finish with a playable file.

## Before anything: two preconditions

1. **An avatar exists.** Look for `avatars/*/avatar.md` with `sheets/sheet.png` at the project root. If there are several, use the one the user names, or ask. If there are none, say so and offer to build one with the `ai-avatar` skill first. Without it, Seedance invents a new face every take.
2. **Artlist is connected.** Look at this session's tools for Artlist's video generation tool. Read its description and parameters now, along with any upload, status or download tools next to it, because the names aren't known in advance. If there are no Artlist tools, stop and tell the user to sign in to the Artlist connector and start a new session. There's no point writing a plan that can't render.

## Flow

```bash
bash <skills>/ai-clone-video/scripts/new_project.sh <slug>     # creates videos/<slug>/
```

### 1. Brief → plan (no stops)
Save the user's description verbatim as `videos/<slug>/brief.md`. Then write the plan straight away:
- **Defaults, unless the brief says otherwise:** Seedance 2.5; 10 s for a single moment, 15 s for a mini-scene with a turn, and up to 30 s only if the brief has that much going on. Use 9:16 if Reels, TikTok, Shorts or "vertical" is mentioned, otherwise 16:9. Render at 1080p with audio on and the avatar's signature outfit. Dialogue is model-voiced unless the user supplies recordings in `refs/audio/`. A model voice won't sound like the user, so when the avatar speaks, offer the choice before rendering: record each line as its own short clip (`line-01.wav` …, matched to `@Audio1` …), as the source workflow did, or accept a generated voice.
- Write `beatmap.md` and `prompt.md` using the layouts in `<skills>/ai-clone-video/references/templates.md`. Paste the avatar's **identity lock** from `avatar.md` as the character section, and describe the location in the prompt as text (no location sheet in this fast path). Keep the two rules that matter most: about 2.5 spoken words per second at most, and one camera move or major action per about 2 s. State the event order explicitly.
- Read the avatar's **known weak spots** and steer around them. For example, if the profile is weak, avoid long side-on shots.

### 2. One confirmation (credits)
Artlist spends credits on every MCP generation, so show a compact card and wait for a yes:

```
Render: <one-line logline>
<duration> · <aspect> · <resolution> · audio on · Seedance 2.5
Avatar: <name> (sheet.png [+ extended])
Lines: "<line 1>" / "<line 2>"
Voice: <"your recordings (refs/audio/)" | "AI-generated, won't sound like you">
Cost: <credits if the tool reports them, else "uses Artlist credits">
Go? (or "draft first": a cheap 480p/720p test, then the final at full resolution once you like it)
```

MCP renders spend credits even on Unlimited plans, so offer the draft option whenever the prompt is new or untested.

If the user already said "don't ask" or "just render" in this conversation, skip the card and render. If they want to see the full prompt, show `prompt.md`.

### 3. Render on Artlist
Call the video generation tool with the prompt and settings from `prompt.md`, and attach the avatar sheet(s) as image references. Pass references the way the tool's schema says (upload tool, asset ID or URL). Never re-host the avatar photos elsewhere to get a URL. If the tool can't take the sheet, tell the user rather than rendering without it. If the tool defaults to a low-resolution draft (Artlist's Seedance default has been reported as 480p), request the planned resolution explicitly. Log the call in `generation-log.md`: time, settings, references, and any job ID.

**If it's asynchronous** (it returns a job ID): poll the status tool until the job finishes or fails. Space the checks out, about every 20–30 s, rather than hammering it, and keep the user posted with one line now and then. A 10–30 s Seedance clip can take several minutes. If it fails, report the tool's error verbatim and offer one retry.

### 4. Download
When the result arrives as a URL, download it into the project and verify that it's a real video:

```bash
bash <skills>/avatar-video/scripts/fetch_render.sh "<url>" videos/<slug>/renders/take-01.mp4
```

If the tool only returns a link to the Artlist web app, with no file, give the user that link and say the file couldn't be pulled down automatically. If it returns the file itself, save it to `renders/`.

### 5. Quick check (before handing over)
```bash
bash <skills>/ai-avatar/scripts/frames.sh videos/<slug>/renders/take-01.mp4 videos/<slug>/renders/take-01-frames.jpg
```
Look at the grid. Does the face match the avatar sheet? Are the right number of people there? Does the action happen in the right order? Are there obvious morphs, extra fingers, garbled text, or a cut-off ending? Mention real problems in one line each. Don't block delivery on them; the user decides whether to re-render.

### 6. Finish and deliver
```bash
bash <skills>/ai-clone-video/scripts/finish.sh --in videos/<slug>/renders/take-01.mp4 --out videos/<slug>/final/<slug>.mp4 [--trim-end <s>] [--vertical]
```
Trim only clear dead air at the end; never cut into the last spoken line. Pass `--vertical` for 9:16. Then deliver in the reply:
- embed the video so it plays inline: `![<slug>](/absolute/path/videos/<slug>/final/<slug>.mp4)`
- the absolute path of the file
- the duration, resolution and what was rendered, in one line
- any issues from step 5, plus the one-line fix you'd try (for "wrong movement", add a short motion reference clip rather than a longer prompt; for "wrong timing", state the order of events)

Offer a re-render with that fix, and confirm credits again before running it.

## Re-renders
Change only what the user asked for. Keep the prompt, settings and references otherwise identical, so the takes are comparable. Save takes as `take-02.mp4` and so on, and log each one in `generation-log.md`.

## Ground rules
- Only render the user's own avatar or a consenting person's. Don't make content that passes the clone off as real in a deceptive context (fake endorsements, impersonation, fake news).
- Downloaded renders stay in `videos/<slug>/`. Don't upload them anywhere unless asked.
