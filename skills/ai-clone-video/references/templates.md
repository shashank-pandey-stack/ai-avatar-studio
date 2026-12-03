# Stage file templates

Copy these layouts. Text in `<angle brackets>` is a placeholder, and the example lines show the level of detail to aim for.

## Contents
- story.md
- beatmap.md
- character.md
- location.md
- dialogue.md
- prompt.md (the final generation prompt)
- generation-packet.md
- generation-log.md

---

## story.md

```markdown
# <Title>

**Idea (user's words):** <one line, verbatim>
**Length:** 30 s · **Aspect:** 16:9 · **Platform:** YouTube

## Story
<Paragraph 1: opening situation and hook, in the first 2 s.>
<Paragraph 2: the turn or reveal.>
<Paragraph 3: escalation.>
<Paragraph 4: payoff and final frame.>

## Dialogue
MAIN: "<line>"
MAIN: "<line>"
SECONDARY (screen-left man): "<line>"

## Camera and sound
<Opening framing, each camera move in order, final framing.>
<Ambience bed, music level, SFX cues tied to moments, how the final frame resolves.>
```

---

## beatmap.md

Contiguous ranges covering 00:00 to the end. One row per range.

```markdown
# Beat map: <Title> (30 s)

| Time | Camera | Action | Dialogue | Sound |
|---|---|---|---|---|
| 00:00–00:02 | Eye-level handheld selfie, medium close-up | Already mid-gesture, looking into lens | L1 | Light ambience starts |
| 00:02–00:07 | Smooth push-in to extreme close-up | Leans toward lens, direct eye contact | L2 | — |
| … | … | … | … | … |
| 00:24–00:30 | Pull back fast, rise to high overhead, settle back to medium close-up | Turns back to lens, small confident smile | L7 | Rising air, restrained impact at peak, settles quiet |

**Ordering constraints:** <e.g. "camera completes the turn before the two men are visible".>
**Word budget check:** <each line ≤ ~2.5 words/sec of its range>
```

---

## character.md

```markdown
# Character: <name / "Main presenter">

## Source
refs/character/selfie.<ext>

## Sheet prompt (image model)
Character reference sheet of the exact person in the attached photo, three panels side by side on a plain light-grey studio backdrop, soft even lighting, photorealistic.
Panel 1: head-and-shoulders close-up, neutral expression, looking at camera.
Panel 2: full body, front-facing, standing straight, arms relaxed.
Panel 3: full body from directly behind, same pose.
Identical face, hairstyle, body proportions and outfit in every panel. Outfit: <top, bottoms, shoes: plain, logo-free>.
No text, no props, no background detail.

## Traits paragraph (pasted into the final prompt)
Hair: <colour, length, texture>. Eyes: <colour>. Skin and facial hair: <tone; beard or stubble; glasses?>. Build: <build>. Outfit: as above.
(Read these from the user's selfie and have them confirm. Never copy them from an example.)

## Secondary characters (text only, no sheets)
- <Screen side> <person>: <hair, one clothing item>. Speaks <line ID> | silent, reacts naturally.
```

---

## location.md

One `## Location A / B …` section per place. A single-location story has just one.

```markdown
# Locations

## Location A: <name> (used 00:00–00:09) → tag @img2

### Description
<Space type and scale, e.g. large open stone plaza. Architecture: style, storeys, materials, roofs, windows, ground-floor details. Ground: paving pattern. Sky and time of day. Light: direction and quality (e.g. late-morning sun from screen-left, long shadows to the right). Crowd: sparse distant pedestrians.>

### Sheet prompt (image model): one three-panel image → refs/location/sheet-a.png
Location reference sheet, three panels side by side, of the same place, photorealistic:
Panel 1: eye-level wide view from the main character's starting position, looking toward <the far side>.
Panel 2: straight-on eye-level view of <the backdrop behind the character as the camera sees it>, level horizon.
Panel 3: top-down overhead view of the whole <plaza> (for interiors: ceiling-removed cutaway), showing layout and <paving>.
<Description condensed.> Keep architecture, materials, sky and shadow direction identical across all three. No people in the foreground.
(If you generate the panels separately, do panel 1 first and attach it as a reference for 2 and 3.)

### Traits paragraph (pasted into the final prompt)
<One dense paragraph of the above, including light direction.>

## Location B: <name> (used 00:09–end) → tag @img3
…same structure…
```

---

## dialogue.md

```markdown
# Dialogue: <Title>

**Voice option:** 2 (recorded) | 1 (native)

| ID | Speaker | Line | Beat | Max dur | Source |
|---|---|---|---|---|---|
| L1 | MAIN | "<line>" | 00:00–00:02 | 1.8 s | refs/audio/line-01.wav → @Audio1 |
| L2 | MAIN | "<line>" | 00:02–00:07 | 4.5 s | refs/audio/line-02.wav → @Audio2 |
| L6b | SECONDARY (screen-left) | "<line>" | 00:19–00:24 | 2 s | model-voiced: casual, surprised |

Max dur = beat range − ~0.3 s, and it covers the whole file (trim silence tight). Secondary IDs = the main line they follow + `b`.

## Recording checklist
- [ ] line-01.wav: "<line>" (≤ 1.8 s, energy: intrigued, half-whisper)
- [ ] line-02.wav: …
Quiet room, mic ~30 cm away, one take per file, WAV, 48 kHz if you can, no music under it.
```

---

## prompt.md

Use this section order. It reads in the same order the model renders, and the locks come before the action so identity and place are fixed before anything moves.

```markdown
# Generation prompt: <Title>

## Prompt
<OVERVIEW: one sentence that frames the whole clip, e.g. "A realistic man demonstrates <premise> in one continuous 30-second creator-style video.">

The main presenter is the exact person shown in @img1 (character sheet): <traits paragraph>. His face, hairstyle, body proportions and outfit remain identical in every frame.

The entire video takes place in the exact <place> shown in @img2 (location sheet): <traits paragraph>.
<Several locations? Replace the line above with one line per location: "From 00:00 until <event> it is the exact <place A> shown in @img2: <traits A>. From <event> to the end it is the exact <place B> shown in @img3: <traits B>.">

<If any traits still read <FILL FROM SELFIE>, put this banner above the prompt: "Not paste-ready: fill the placeholders and generate the sheets first.">

<Pronouns: use the character's own; "he" below is only an example.>

00:00–00:02 — <framing>. <action>. Using @Audio1, he says, "<L1>". <sound>.
00:02–00:07 — <camera move>. <action>. Using @Audio2, he says, "<L2>".
…
00:12–00:19 — <move>. <transformation, described as rigid / weighted / ordered, e.g. "the buildings keep their windows and roofs in their original order while their orientation changes">. The camera tilts upward at the same progressive rate as @Video1. <scale reference kept in frame>. <sound>.
00:19–00:24 — Only after <X>, <Y>. When the camera settles, <secondaries already in place, screen sides, looks>. Using @Audio6, he says, "<L6>". Only the man on screen-left replies, "<L6b>". Generate his voice and lip sync natively. The man on screen-right stays silent and reacts naturally.
00:24–00:30 — <final move>. Using @Audio7, he says, "<L7>". <final frame>.

AUDIO
Use the supplied presenter audio references exactly, keeping his recorded voice and inflections. Generate the secondary voice and lip sync natively. Keep <ambience> throughout. Layer <SFX per beat>. <music level>.

CONTINUITY
One main presenter throughout, identical face and body in every frame. <N> secondary characters appear only after <beat>, and only <who> speaks. One permanent <location> throughout: the architecture, sky and shadow direction stay unchanged in every shot and match the location references, not a new design. (Several locations: "<A> until <event>, then <B> to the end, each matching its own references; neither light direction changes within its location.")

## Settings
- Model: <Seedance 2.5 / other>
- Mode: video, reference-to-video
- Duration: 30 s (smart duration: off)
- Aspect: 16:9
- Resolution: 1080p (draft at 720p to save credits)
- Audio: on

## References (attach in this order)
| Tag | File | Purpose |
|---|---|---|
| @img1 | refs/character/sheet.png | identity lock |
| @img2 | refs/location/sheet-a.png | location A lock (three-panel) |
| @img3 | refs/location/sheet-b.png | location B lock (only if a second location) |
| @Audio1–7 | refs/audio/line-01…07.wav | presenter voice |
| @Video1 | refs/motion/<name>.mp4 | motion for 00:12–00:19 (only if needed) |
```

---

## generation-packet.md (no generation tool connected)

```markdown
# Generation packet: <Title>
Run these in order in <tool>. Prompts live in the linked files; don't copy them here.

1. **Character sheet.** Image model <GPT Image 2 / other>. Prompt: character.md › Sheet prompt. Attach: refs/character/selfie.jpg. Save as refs/character/sheet.png.
2. **Location A sheet.** Prompt: location.md › Location A › Sheet prompt. Save as refs/location/sheet-a.png.
3. **Video.** Model <Seedance 2.5 / other>. Prompt: prompt.md › Prompt. Settings: prompt.md › Settings. Attach in the order of prompt.md › References. Save as renders/take-01.mp4.
Then tell Claude "take 01 is in"; it will review the take and log it.
```

---

## generation-log.md

```markdown
# Generation log: <Title>

## Take 01 · <date> · <model> · 720p · 30 s
**Refs:** @img1 @img2 @Audio1-7
**Result:** renders/take-01.mp4
**What was wrong:** <e.g. city fold stretched like rubber; secondaries arrived during the turn>
**Diagnosis:** motion | look | timing | drift
**Change for next take:** <e.g. added @Video1 motion reference, cut to 6 s; added "only after the turn completes">

## Take 02 …
```
