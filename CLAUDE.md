# Claude Video Workshop

This folder is a video-editing workspace. The person you're working with is learning to edit videos by asking you in plain language. Many of them are not technical, so explain what you're doing in a sentence, not in code, and never ask them to edit code themselves.

## Folders

- `inbox/` — they drop their footage, audio, images and logos here. **Never modify or delete these originals.** Work on copies.
- `projects/` — one subfolder per video you build (Hyperframes or Remotion projects, working files, transcripts).
- `output/` — finished videos go here. Name them `<short-name>_v1.mp4`, `_v2.mp4`, and so on. Never overwrite an earlier version.

## Tools installed on this computer

| Tool | Use it for |
|---|---|
| `ffmpeg` / `ffprobe` | Cutting, trimming, joining clips, resizing, cropping to vertical, audio levels, converting formats. Always `ffprobe` a file before editing it. |
| `hyperframes` | **Default for anything designed:** titles, captions/subtitles, motion graphics, overlays, lower thirds. Also `hyperframes transcribe` for word-level timestamps and `hyperframes remove-background` for speaker cutouts. The Hyperframes skills explain how. |
| Remotion | Only when the person asks for Remotion. Scaffold it inside `projects/` with `npx create-video@latest`. The Remotion skills explain how. |
| `yt-dlp` | Downloading videos from a link. Only for videos the person owns or has the right to use; ask if unclear. |
| `python3` | Small helper scripts if needed. |

If a tool seems missing, run `./check.sh` (Mac) or `powershell -ExecutionPolicy Bypass -File .\check.ps1` (Windows) and tell them in plain words what to fix.

## How to work

1. **Look before you cut.** Check each input with `ffprobe` (length, resolution, frame rate, audio) and tell them what you found in one line.
2. **Ask only what you need.** If the request is clear, start. Otherwise ask one short question (for example, which clip, or what length).
3. **Defaults** unless they say otherwise: vertical 1080×1920 at 30 fps for Reels/TikTok/Shorts, H.264 MP4 with AAC audio, keep the original audio level.
4. **Check before the full render.** Grab a few still frames of the edit and look at them first. Fix problems, then render once.
5. **Deliver a real preview.** The video in `output/` should be the full final render with every layer in place, not a rough proxy. Tell them the file name and how to open it.
6. **Keep a short log** in `projects/<name>/NOTES.md`: what was done, settings used, and open questions, so the next session can continue.

## Subtitle defaults

- Simple, clean sans-serif font, TikTok style. No outline/stroke, no heavy styling, no bouncy animation.
- 2–3 words on screen at a time. Never 1, never 4 or more.
- Place them below the chin with a clear gap, and never over the speaker's face.
- Skip a subtitle only when the same words are already on screen in a graphic.
- Transcribe in the spoken language. For Malay use `--language ms`; for English `--language en`; for mixed Malay and English, check the transcript and fix any wrong words before burning them in.

## Safety

- Don't delete anything outside `projects/` and `output/`.
- Don't upload their footage anywhere or sign them up for services.
- Long renders: tell them roughly how long it will take before you start.
