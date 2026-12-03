# Avatar prompts

Fill the `<slots>` from `avatar.md`. Wording that fights the "AI look" (plastic skin, beautified features) is built into each prompt on purpose, because image models beautify by default. Keep it in.

## Contents
- Core sheet
- Extended sheet
- Fix round
- Identity lock (for video prompts)
- Screen test (video)

---

## Core sheet

Attach: all photos in `photos/` (front first).

```
Character reference sheet of the exact person in the attached photos. Photorealistic studio photography, not an illustration.
Three panels side by side on one image, each on a plain light-grey seamless backdrop, soft even front lighting, neutral colour grade, sharp focus, 85mm lens look with no wide-angle distortion.
Panel 1: head-and-shoulders close-up, neutral relaxed expression, looking straight into the camera.
Panel 2: full body, front-facing, standing straight, arms relaxed at the sides.
Panel 3: full body from directly behind, same pose.
Identity: <traits paragraph>. Keep the distinctive marks exactly: <marks>.
Preserve the real person's features exactly as in the photos. Do not beautify, slim, de-age or symmetrise the face. Natural skin texture with visible pores, fine lines and slight unevenness; no retouching or airbrushing.
Outfit, identical in panels 2 and 3: <signature outfit>. No logos, text, jewellery or accessories unless listed.
Same face, hairstyle, body proportions and outfit in every panel. No props, no background detail, no text or labels.
```

Settings: landscape (about 3:2), highest quality offered.

---

## Extended sheet

Attach: the approved `sheets/sheet.png` first, then the photos.

```
Head reference sheet of the exact person in the first attached image, photorealistic studio photography, plain light-grey backdrop, soft even lighting, 85mm look.
Top row, head-and-shoulders, neutral expression: front; three-quarter left; three-quarter right; full side profile (left).
Bottom row, front-facing head-and-shoulders: natural closed-mouth smile; speaking mid-word with teeth slightly visible; surprised with raised brows.
Identity: <identity lock>. Same hair, skin texture, marks and outfit neckline in every cell. Do not beautify. Natural skin with visible pores. No text or labels.
```

---

## Fix round

Attach: the best sheet so far first, then the front photo. Change one or two things per round only, and name them precisely.

```
Edit the attached character sheet. Keep everything else identical: layout, lighting, outfit, pose and all other features.
Change only: <e.g. "make the nose slightly wider at the base and less upturned, matching the second photo"; "add the small mole below the left eye"; "restore natural skin texture with visible pores; remove the smoothing">.
```

Common fixes:
- **plastic skin:** "restore natural skin texture with visible pores and slight redness; no smoothing"
- **too young or slim:** "match the face's real fullness and age from the photos; do not slim or de-age"
- **generic features:** name the feature and point to the photo that shows it best
- **hair drift:** "hair exactly as in photo 1: <colour, length, texture, parting>"

---

## Identity lock (pasted into every video prompt)

```
The main character is the exact person shown in @img1 (character sheet): <2-3 sentences: face, hair, skin, build, marks, outfit>. Their face, hairstyle, body proportions and outfit remain identical in every frame.
```

If the extended sheet is attached too: "…shown in @img1 and @img2 (character sheets)…".

---

## Screen test (video)

Attach: `sheets/sheet.png` as @img1 (plus the extended sheet as @img2 if you have one). Settings: 8 s, 16:9, 720p, audio on.

```
<identity lock>
Plain light-grey studio backdrop, soft even key light, static camera at eye level, medium close-up.
00:00–00:03: they look into the lens and say naturally, "Hi, this is my AI avatar test."
00:03–00:06: they slowly turn their head to their left into a three-quarter view, then back to the lens.
00:06–00:08: a small natural smile, then hold.
Natural skin texture, natural blinking, realistic teeth and lip sync. No camera movement, no music.
```
