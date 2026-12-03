---
name: ai-clone-video
description: Plan and produce a single-take AI video starring the user's own AI clone (or any consistent character). The pipeline goes idea → story → second-by-second beat map → character sheet from a selfie → location sheet → dialogue and audio references → one chronological video-model prompt (Seedance-style, up to 30 s with co-generated audio) → generation → fixes → trim, sound and 1080p export. Use this whenever the user wants to make a video starring their AI clone, an AI influencer clip, a talking-head AI short, a "this isn't real" hook, a location reference sheet, a beat map, or a Seedance, Artlist, Veo, Kling or Sora video prompt, even if they don't say "pipeline". To create or improve the avatar itself, use the ai-avatar skill instead.
---

# AI clone video pipeline

> **Paths.** `<skills>` below means the folder that holds this skill's folder (the parent of the skill's base directory, shown when the skill loads). Run every command from the user's project root; outputs go there, never inside the skills folder.

This produces one continuous AI-generated clip (up to about 30 s) in which a locked main character acts in a locked location, says scripted lines and is filmed with directed camera moves, with audio generated in the same pass. Claude does the writing and directing: story, beat map, sheet prompts, dialogue plan and final prompt. A video model does the rendering.

The method comes from a creator workflow: Claude, then GPT Image 2 for the sheets, then Seedance 2.5 on Artlist through its MCP. The stages work with any image or video model that accepts reference images, audio and video.

## Where work lives

Each video gets its own folder: `videos/<slug>/`, relative to the project root. Create it with:

```bash
bash <skills>/ai-clone-video/scripts/new_project.sh <slug>
```

Every stage writes one file there, so a run can stop and resume. When the user comes back to an existing slug, read `status.md` and continue from the first stage that isn't `[x]`. Mark each stage `[~]` when it's drafted (add a short note on what's still missing, e.g. "awaiting selfie"), and `[x]` once the user has accepted it and its assets exist. Run every command from the project root and give paths in full (`videos/<slug>/renders/…`).

```
videos/<slug>/
  status.md        stage checklist
  story.md         1
  beatmap.md       2
  character.md     3  (sheet prompt + traits)
  location.md      4  (sheet prompt + traits, one section per location)
  dialogue.md      5
  prompt.md        6  (final generation prompt + settings + reference list)
  generation-packet.md 7 (only when no generation tool is connected)
  generation-log.md 7-8 (each attempt, what was wrong, what changed)
  refs/character/  selfie in, sheet out
  refs/location/   location sheet images
  refs/audio/      recorded lines (line-01.wav …)
  refs/motion/     motion reference clips the user supplies
  renders/         raw generations
  final/           edited export
```

Read `references/templates.md` for the exact layout of each stage file before you write it. Those layouts are what make the final prompt assemble cleanly.

## Stages

### 1. Story (`story.md`)
Turn the user's one-line idea into a complete story of the target length, with **title**, **story** (a few short paragraphs: what happens, where, who), **dialogue** (speaker: line), and **camera and sound** (opening framing, every move, ambience, music and SFX cues). Write a specific storyline, not "a cool cinematic video". The point is a hook that stops someone scrolling in the first two seconds. If the user gave only a vibe, ask at most two questions (main character? location? length? aspect ratio?). For anything they didn't specify, assume 30 s, and 16:9 for YouTube or 9:16 for Reels, TikTok or Shorts. Anything they did state wins. Use the main character's actual pronouns; the templates say "he" only as an example.

### 2. Beat map (`beatmap.md`)
A chronological, second-by-second blueprint: contiguous time ranges that cover the whole duration, e.g. `00:00–00:02`. Each range lists **camera** (framing plus move), **action**, **dialogue** (with its line ID) and **sound**. Keep every spoken line inside a range long enough to say it: about 2.5 words per second is a safe ceiling. Budget action too. Allow roughly one camera move or one major action per 2 s; a 1 s range holds one small thing (a glance, a hold). Video models follow explicit event order much better than implied order, so when two things must happen in sequence, give them separate ranges or say "only after X, Y".

### 3. Character sheet (`character.md`, `refs/character/`)
The video model needs locked reference images of the main character, or it recasts the actor every few seconds. **If the main character is the user and `avatars/<name>/avatar.md` exists** (made with the `ai-avatar` skill), use it: copy `sheets/sheet.png` (and `sheet-extended.png` if present) into `refs/character/`, paste its identity lock and outfit into `character.md`, note its known weak spots, and skip the rest of this stage. If the user has no avatar yet, suggest building one with `ai-avatar` first, because a reusable avatar beats a one-off sheet. Otherwise make a one-off sheet as below. Ask for **one clear selfie** (front-facing, even light, face unobstructed) and save it as `refs/character/selfie.*`. Then write an image prompt for a three-panel sheet on a plain light-grey studio backdrop, all panels the same outfit and proportions:
1. face close-up, neutral expression
2. front-facing full body, standing, arms relaxed
3. full body from behind

The sheet is **one composite image** (one reference tag). Once the selfie arrives, read the traits off the photo yourself and ask the user to confirm or correct them. Then write a **traits paragraph** (hair, eyes, skin, facial hair, glasses, build, exact outfit) for the final prompt. If there's no selfie yet, keep going: write `<FILL FROM SELFIE: …>` placeholders, mark the stage `[~]`, and carry the placeholders into `prompt.md` with a "not paste-ready" banner. For the outfit, use what the user asks for. If they don't say, propose a plain, logo-free outfit that suits the scene and mention it. Make sheets for the **main character only**. Describe secondary characters in text and let the video model invent them, which saves credits. Only generate a clone of the user, or of someone who has clearly consented. If the selfie is plainly of someone else (a celebrity, a stranger), stop and ask.

### 4. Location sheet (`location.md`, `refs/location/`)
The same idea for the environment. Write a detailed description: architecture, materials, storeys, roofs, ground texture, sky, time of day, light direction, crowd density. Then prompt for three views of the *same* place:
1. eye-level wide from the main character's starting position, i.e. what they look at
2. the backdrop behind the character as the camera sees it, straight-on (the key façade, or the wall behind them)
3. top-down overhead view of the whole space (for interiors, a ceiling-removed cutaway)

To keep the views consistent, generate view 1 first, then attach it as a reference when generating views 2 and 3. By default, compose the three views into **one three-panel image per location** (one tag), because video tools cap the number of reference slots. Use separate images only when the tool has room and a view needs full resolution.

**Several locations** (the story moves or transforms from one place to another): give each its own section in `location.md`, its own sheet, its own tag, and its own light direction. State in the beats exactly when each location applies.

Pin light and shadow direction. It's the detail most likely to drift between shots.

### 5. Dialogue (`dialogue.md`, `refs/audio/`)
Number every main-character line, matching the beat map. Ask the user which voice option they want:
- **Option 1, native.** The video model generates the speech from the prompt text. It's fastest, with nothing to record.
- **Option 2, recorded.** The user records each line as a separate file (`refs/audio/line-01.wav` …), which is attached as audio references so the model matches their real voice and inflections. This gives better results, and the video's creator used it for most lines.

Either way, **secondary characters' lines stay model-voiced**: write who says what and in what tone, and the model generates the voice and lip sync. Main lines are `L1…Ln`, matching `line-0N.wav` and `@AudioN`. A secondary line takes the ID of the main line it follows plus `b` (`L4b`), so the numbers stay in step. Each line's max duration is its beat range minus about 0.3 s, and it's the length of the whole file, so the user should trim silence tight. Give the user a recording checklist with the exact wording, the max duration per line, and tips: quiet room, about 30 cm from the mic, one take per file, with the delivery matching the scene's energy.

### 6. Final prompt (`prompt.md`)
Merge the beat map, character traits, location traits and dialogue timing into **one chronological generation prompt** for the whole clip, in the section order from `references/templates.md`: overview → character lock → location lock → timestamped beats → AUDIO → CONTINUITY. Refer to attachments by tag the way the target tool expects (Seedance-style UIs use `@img1`, `@Audio3`, `@Video1`). In the prompt, tie each recorded line to its beat ("Using @Audio2, the presenter says …"). Below the prompt, add a **settings** block (model, duration, aspect ratio, resolution, audio on) and a **reference list** mapping each tag to its file. Turn on smart or auto duration only if the user doesn't know the length. Count the references. If the tool's limits are known and the list goes over them, drop the least important first: merge short adjacent recorded lines, make a minor line model-voiced, or combine sheets. If the limits aren't known, flag the count.

### 7. Generate (`renders/`, `generation-log.md`)
Look at which tools this session actually has. If an image or video generation MCP is connected (for example Artlist, or another provider the user has set up), read its tool descriptions and use them: first the character and location sheets (stages 3–4, saving results into `refs/`), then the video, with `prompt.md`, the references and the settings. Generation spends the user's paid credits, so confirm once per batch before you submit, and say roughly how many generations you're about to run.

If no generation tool is connected, don't stall. Write `generation-packet.md` as an ordered run sheet: (1) the character sheet prompt and the selfie to attach, (2) the location sheet prompts in generation order, (3) the video prompt, settings and attachment list. Point to the prompt sections in `character.md`, `location.md` and `prompt.md` rather than copying them, so there's a single source to edit. Sheets must exist before the video. Say what each output should be saved as (`refs/character/sheet.png`, `renders/take-01.mp4` …). Log every attempt in `generation-log.md`.

### 8. Review and fix (`generation-log.md`)
Watch or ask about each render. To look at one yourself, sample frames with ffmpeg (`ffmpeg -i render.mp4 -vf fps=1/2,scale=640:-1,tile=3x3 sheet.jpg`) and read the image. Fix with the smallest change that targets the failure:
- **The look is wrong** (face, outfit, place): tighten the traits or regenerate the sheet. Don't rewrite the story.
- **The motion is wrong** (the model gets the idea but not the movement, e.g. a city fold rendered as rubbery stretching): **don't make the prompt longer.** Add a short **motion reference clip** that shows the movement, then point the beat at it ("the camera tilts upward at the same progressive rate as @Video1"). The user must supply the source footage and have the right to use it. Cut it with `scripts/cut_reference.sh`.
- **The timing is wrong** (characters appear early or late): state the order explicitly ("the camera completes its turn first; only then are both men already standing opposite the presenter").
- **Secondary-character drift**: give each one a screen side and a one-line look, and say who speaks and who stays silent.

Record the problem, the change and the result each time, so the next video starts smarter.

### 9. Finish (`final/`)
A raw generation is material, not a finished film. Using `scripts/finish.sh`: trim dead air at the end and start, optionally lay a licensed music bed or SFX under the generated audio, and export H.264/AAC at 1080p:

```bash
bash <skills>/ai-clone-video/scripts/finish.sh \
  --in videos/<slug>/renders/take-03.mp4 --out videos/<slug>/final/<slug>.mp4 \
  --trim-start 0 --trim-end 1.5 [--music videos/<slug>/refs/music.mp3 --music-db -18] [--vertical]
```

Pick the trim values from the render, not the example. Check that the trim doesn't cut into the last beat (the payoff). Pass `--vertical` for 9:16 deliverables. A 16:9 source exported vertical gets letterboxed, so generate vertical in the first place.

For heavier edits (cuts between takes, captions, SFX on specific beats), tell the user to finish in Premiere or CapCut, and hand them the beat map as an edit guide.

## Ground rules
- The scripts depend only on `ffmpeg` and `ffprobe` (`brew install ffmpeg`).
- Never put a real person's likeness, name or voice in a generation unless it's the user or someone who has consented. Don't make content that passes the clone off as real in a deceptive context (fake endorsements, impersonation, fake news). The intended use is a hook that reveals itself as AI.
- Model capabilities (30 s single pass, co-generated audio, reference tags, smart duration) are as of late 2026 for Seedance 2.5. Check the connected tool's own descriptions rather than assuming them.
