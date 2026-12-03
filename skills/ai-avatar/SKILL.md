---
name: ai-avatar
description: Create the user's own photoreal AI avatar, a locked character reference sheet built from their photos, which video models such as Seedance 2.5 use to keep their face and body identical in every frame. Covers taking the right photos, reading and confirming traits, a signature outfit, generating the sheet on Artlist (GPT Image 2 or similar) through its MCP, checking likeness against the real photos, an optional extended sheet and a short motion screen test, then saving a portable avatar kit for any video workflow. Use this whenever the user wants to create, improve, fix or re-do their AI avatar, AI clone, AI twin or digital double, make a character sheet of themselves, make an avatar look more like them, or prepare reference images of themselves for AI video, even if they don't say "avatar".
---

# AI avatar

> **Paths.** `<skills>` below means the folder that holds this skill's folder (the parent of the skill's base directory, shown when the skill loads). Run every command from the user's project root; outputs go there, never inside the skills folder.

The goal is a reference kit that makes any video model render **this specific person** convincingly, from any angle and in motion. The kit is used, not just looked at: every later video attaches the sheet and pastes the identity text. So likeness and consistency matter more than a pretty picture.

How it works, as shown in the source workflow: one or more real photos go to an image model (GPT Image 2 on Artlist), which produces a three-panel **character sheet** on a plain backdrop: face close-up, front full body, back full body, all in the same outfit. Seedance then uses that sheet as `@img1` in every generation. The video model doesn't create the avatar; it only follows the sheet. A weak sheet means a weak clone in every video.

**Consent:** only build an avatar of the user themselves, or of someone who has clearly agreed. If the photos plainly show someone else (a celebrity, a stranger, an ex), stop and ask.

## Where the work lives

```bash
bash <skills>/ai-avatar/scripts/new_avatar.sh <name>     # e.g. alex (your first name)
```

This creates `avatars/<name>/` at the project root:

```
avatars/<name>/
  avatar.md       the kit: traits, identity lock, outfit, file list, history (self-contained, portable)
  photos/         the user's real reference photos
  sheets/         generated sheets (sheet-v1.png …; the chosen one is copied to sheet.png)
  tests/          screen-test clips and frame grids
  checks/         side-by-side likeness comparisons
```

If `avatars/<name>/avatar.md` already exists, read it and continue from where it left off (its **Status** section). When the user asks to improve the avatar, start at step 5 with the current sheet; don't start over.

Read `references/prompts.md` before writing any generation prompt. It has the sheet, extended-sheet, screen-test and fix prompts.

## Steps

### 1. Photos (the biggest lever on realism)
Ask for **3–5 recent photos**. Explain why each one matters, because people tend to send one filtered selfie:
- **front, neutral face, eyes to lens**: the anchor
- **3/4 left** and **3/4 right**: the shape of the nose and jaw, which a front shot hides
- **one full-body shot** standing, if possible in the outfit they want the avatar to wear
- optionally a **side profile**

Quality rules: daylight or soft window light, no beauty filter or portrait mode, no sunglasses or hat, hair the way they usually wear it, and the full-resolution original rather than a WhatsApp or Instagram-compressed copy. Have someone else take them with the **rear camera from about 1.5 m at 2× zoom**. An arm's-length selfie with the wide front camera enlarges the nose and narrows the face, and the image model copies that distortion. If only one selfie is available, proceed (the source workflow used one), but say that likeness will be weaker and more photos are the first fix.

The user can drop the files into `avatars/<name>/photos/` themselves, or attach them in chat, in which case copy them there. Name them `front.jpg`, `three-quarter-left.jpg` and so on. Look at each one yourself (Read the image) and flag problems: blur, a filter, heavy shadow, an obstructed face, wide-angle distortion.

### 2. Traits and identity lock
From the photos, write the **traits** into `avatar.md`: face shape, skin tone and texture, eye colour and shape, brows, nose, lips, jaw, facial hair, hair (colour, length, texture, parting, hairline), build, approximate age, and **distinctive marks** (moles, scars, freckles, asymmetry, a gap in the teeth). Distinctive marks are what make a clone read as *you* rather than as "a similar-looking guy", so look for them deliberately. Then show the traits to the user and ask them to correct anything. They know their face better than a photo does.

Condense the traits into the **identity lock**, a 2–3 sentence paragraph pasted into every video prompt (template in `references/prompts.md`).

### 3. Signature outfit
Ask what the avatar should wear. Recommend **one signature outfit**: plain, logo-free, solid colours, nothing with fine patterns (stripes and checks shimmer in video). Reusing the same outfit across videos makes the clone recognisable as a character and keeps the sheet reusable. Write it into `avatar.md`. Extra outfits can be added later as their own sheets (`sheet-<outfit>.png`).

### 4. Generate the core sheet
Look at the tools this session actually has. Artlist's MCP (`mcp.artlist.io/mcp`) is the intended route. Read its tool descriptions to find image generation and choose the model (GPT Image 2 if it's offered, otherwise its most photoreal option). Don't assume tool or parameter names. Check how the tool takes reference images (a file upload, a URL, an asset ID). If it can't take the local photos, use the manual run below. Never upload the photos to some other host just to get a URL. If no Artlist tools show up, ask the user to sign in to the Artlist connector and start a new session.

Generation spends Artlist credits, so before each batch say what you're about to run and roughly how many images, then wait for an OK. A good first batch is **2–4 variants** of the core sheet prompt with all the photos attached. Save each one as `sheets/sheet-v1.png`, `v2` and so on, and log the model, prompt and date in `avatar.md › History`.

**No generation tool available:** write the exact prompt, the attachment list and the settings into `avatar.md › Manual run`, ask the user to run it in Artlist's web app, and have them drop the results into `sheets/`. Then continue from step 5.

### 5. Likeness check
For each candidate, make a side-by-side against the front photo and look at it. Pass `--crop-third` so only the sheet's face panel (the left third) is shown, at a size where features can be compared:

```bash
bash <skills>/ai-avatar/scripts/compare.sh avatars/<name>/photos/front.jpg avatars/<name>/sheets/sheet-v1.png avatars/<name>/checks/v1.jpg --crop-third
```

Compare feature by feature: face shape, eyes, nose, mouth, jaw, hairline, skin texture, marks. Report honestly what differs; "looks great" helps nobody. Common failures are a smoothed, plastic-looking skin, a younger or slimmer face, a generic nose, missing moles and changed hair texture. Then ask the user to rate the best candidate (does it look like you, would a friend be fooled?), because they're the real judge.

To fix, change one or two things per round with targeted edits ("keep the mole under the left eye", "nose slightly wider at the base", "keep visible pores and under-eye texture"), using the best sheet plus the photos as references. Fix prompts are in `references/prompts.md`. Stop after about three rounds without improvement and suggest better photos instead, because more prompting rarely beats a better source photo.

When the user approves one, copy it to `sheets/sheet.png` and record which version it was.

### 6. Extended sheet (optional, recommended for close-up-heavy content)
The core sheet has no profile or expression information, so a model guesses at those during head turns and while talking. Offer an extended sheet: front, 3/4 left, 3/4 right and side profile heads, plus 2–3 expressions (smiling, speaking mid-word, surprised), as **one image** (`sheets/sheet-extended.png`). Keep it to one image, because video tools limit reference slots. Check likeness the same way.

### 7. Screen test (optional, costs a video generation)
A sheet can look right and still fall apart in motion. Offer one short Seedance clip (5–10 s, 720p to save credits) with the sheet as `@img1`, using the screen-test prompt in `references/prompts.md`: talking to camera, a slow head turn, a smile, on a neutral background. Save it to `tests/test-01.mp4`, then sample frames and look:

```bash
bash <skills>/ai-avatar/scripts/frames.sh avatars/<name>/tests/test-01.mp4 avatars/<name>/tests/test-01-frames.jpg
```

Check whether the face holds through the turn, whether the teeth and mouth look natural mid-word, whether the skin stays textured, and whether anything morphs. If the face drifts in profile, the extended sheet (step 6) is the fix. If it drifts everywhere, go back to step 5.

### 8. Package the kit
Finish `avatar.md` so it's self-contained. Someone with only this folder, on another machine and in another workflow, should be able to use the avatar:
- **How to use:** attach `sheets/sheet.png` as the first image reference (`@img1`), plus `sheet-extended.png` if the shot is close or turning; paste the identity lock into the prompt; then describe the scene.
- the approved version, the model used and the date
- the traits, identity lock and outfit
- known weak spots from the screen test (e.g. "profile slightly off; avoid long side-on shots")

Offer to zip it for moving to another machine (`cd avatars && zip -r <name>-avatar.zip <name> -x '*/photos/*'`). By default leave the original photos out of the zip, since they're the most sensitive files and the sheet is what other workflows need.

## Privacy
The photos and sheet are biometric data. Keep them in this folder. Don't upload them anywhere except the generation tool the user chose. Don't put them in Notion or a shared artifact unless the user asks.
