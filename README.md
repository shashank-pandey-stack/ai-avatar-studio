# AI Avatar Studio

A Claude Code plugin. Make a photoreal AI avatar of yourself from a few photos, then describe a scene and get back a finished video of your avatar, rendered with Seedance 2.5 on [Artlist](https://artlist.io) through Artlist's MCP.

## What's inside

| Skill | Say something like | What you get |
|---|---|---|
| `ai-avatar` | "create my AI avatar" (plus 3–5 photos) | A three-panel character sheet: face, front and back, all in one outfit. It's checked for likeness against your photos and saved as a reusable kit in `avatars/<name>/`. |
| `avatar-video` | "make a 15s vertical video of me in a café saying …" | Claude writes the shot plan and prompt, asks once before spending credits, renders on Artlist, downloads the result, checks it, and hands back `videos/<slug>/final/<slug>.mp4`. |
| `ai-clone-video` | "plan a 30s AI clone video, step by step" | The full director's pipeline: story, second-by-second beat map, location sheets, recorded dialogue, one chronological prompt, fixes and export. Use it when you want control over every stage. |

The plugin also registers the Artlist MCP server (`https://mcp.artlist.io/mcp`).

## Requirements

- **Claude Code**
- **A paid Artlist account.** Every render through the MCP spends Artlist credits, **even on Unlimited plans**. Check your balance first, and use "draft first" (480p/720p) while you test prompts.
- **ffmpeg** (includes ffprobe): `brew install ffmpeg` on macOS, `sudo apt install ffmpeg` on Debian/Ubuntu.

## Install

```
/plugin marketplace add shashank-pandey-stack/ai-avatar-studio
/plugin install ai-avatar-studio@ai-avatar-studio
```

To install from a downloaded copy instead, unzip it and run `/plugin marketplace add /path/to/ai-avatar-studio`, then use the same install command.

Then connect Artlist: run `/mcp`, choose **artlist**, and sign in with your Artlist account. Start a new session afterwards so the tools load.

## Use it

1. Open Claude Code in the folder where you want your avatar and videos to live. They're saved there, under `avatars/` and `videos/`.
2. Say **"create my AI avatar"** and send photos:
   - front, neutral face
   - three-quarter left and three-quarter right
   - one full-body shot

   Use daylight and no filters. Have someone else take them with the back camera from about 1.5 m, because arm's-length selfies distort the nose. One selfie works too, but the likeness will be weaker.
3. Approve a sheet once it looks like you.
4. Describe any video: **"make a video of me …"**. You get an MP4 back.

**Your voice:** by default the avatar speaks with an AI-generated voice that won't sound like you. To use your real voice, record each line as its own short clip when Claude asks, which it does before every render with dialogue.

## Privacy and consent

- Your photos and avatar are biometric data. They stay in your project folder and are only sent to Artlist when you generate.
- Only make an avatar of yourself, or of someone who has clearly agreed.
- Don't use it to pass a clone off as a real person in a deceptive way: no fake endorsements and no impersonation.

## Credits

The workflow is adapted from a public tutorial on cloning yourself with Claude and Seedance 2.5. The templates, prompts and scripts are written from scratch.

MIT licensed.
