---
name: "making-walkthroughs"
description: "Walkthrough: a narrated, captioned MP4 of a slice, a design or a PR, what it changes, why and how, watched instead of reading it. Load in a Walkthrough thread, in a thread asked for a walkthrough, or when making or reviewing one."
---

The viewer watches the walkthrough instead of reading what it shows: what changes, why, how, and what shows it works. One idea per scene, spoken plainly, shown in the project's design system. Uses:
- **Our slice** (Walkthrough thread), one walkthrough per slice. Input: the slice's branch and drafted PR body. Output: `walkthrough/<epic>/walkthrough-<i>-<slice>.mp4`, linked as the first bullet under the PR's Evidence section.
- **A story before design.** Input: the epic draft, `scope/<epic>/epic-draft.md`. Output in `scope/<epic>/`.
- **A design.** Input: its tree, `design/<epic>/tree.md`. Output in `design/<epic>/`.
- **A teammate's PR** (Review thread). Input: the PR's description and diff. Output: `walkthrough/review/<repo>-<pr>.mp4`, linked from the review report.

Each with its `.srt` and `.vtt` beside it, published as a page.

**Settings.** Voice, language and speed come from the project's walkthrough setting; tokens, fonts, radius and page margin from its design-system setting. Either setting unset: ask the owner and propose adding it to the project instructions via the coordinator. The owner says the project has no design system: read the claude-artifacts `guide` design topic and use its default look; guide unavailable: ask the owner.

## Steps

1. **Script.** From the input (a teammate's PR: its description and diff; claim nothing the input does not show): what was built, why, what shows it works. 60-120 s spoken (a slice's walkthrough may run longer, as short as covering each of its stories allows), 5-8 scenes (more for a slice that needs them), at most 2 sentences a scene. Write `script.json`: `[{"id":"s1","lines":["Sentence one.","Sentence two."]}, ...]`, for the ear (Spoken script). **Done:** every claim in the input maps to one scene, the script reads aloud with nothing spelled out, and a fresh-context check of the script against the input passes (numbers, attribution, no overclaims such as "every"). Fix wording here, while it costs no audio or render.
2. **Voice.** Copy this skill's `scripts/` to the thread's scratch folder, then `mkdir -p out` and `python voice.py script.json out/ --voice <voice> --lang <lang> --speed <speed>`. It writes `voice.wav` (mastered), `timeline.json` (scene starts, caption cues), `captions.srt` and `captions.vtt`, and prints every line's phonemes: fix any new misread (Voice) and re-run. The audio leads, the picture follows. **Done:** every line's phonemes checked, loudness in range.
3. **Look.** Fill `scenes.html`'s `:root` roles (`--ink --paper --surface --accent --highlight --error --muted --mark --success --action`), `--radius` and `--margin` from the design system's token snapshot; open the system itself only when a scene needs a token the snapshot lacks. Put its fonts in `fonts/` as local files and point the `@font-face` rules at them; a missing font silently falls back. An unfilled colour role stops the render with `design token <name> is unfilled in scenes.html`; an unfilled radius or margin stops it with `ReferenceError: seek is not defined`. **Done:** no colour, font, size or radius in the scenes that the system lacks.
4. **Scenes.** In `scenes.html`, paste `timeline.json` and write one `scene(id, build)` per scene: `build(g)` draws into its group and returns `update(t)`. Use `isoWorld`, `blocks` and `arrow` for diagrams, `card` for numbers, code and lists, `ramp(t, from, len)` to time things to the cues. Block fills are roles (`"var(--accent)"`). Follow Diagrams and Layout. **Done:** every scene renders correctly at any `t`.
5. **Render.** `node render.js scenes.html out/`: frame ranges in parallel, one page per CPU, 30 fps, H.264 `yuv420p` CRF 18, AAC 48 kHz; writes `walkthrough.mp4` and `contact.png` (one frame per second). Frames carry no captions. **Done:** MP4 written, picture and voice in sync at every scene start.
6. **Review.** Facts were checked in step 1; here check the picture only. Run the Review gate against `contact.png` and the loudness numbers, in this thread, not a subagent. Fix and re-render until all pass. **Done:** every check passes.
7. **Publish.** Publish the walkthrough as an artifact page with `publish_files`: MP4 and a clickable chapter list, in the design system. The video stays pinned in view while the page scrolls (`position: sticky; top: 0`). Captions come from the `.vtt` as a `<track default>`, drawn by the player on its black background; never burn captions into the frames. **Done:** page URL works; the video stays in view when scrolled to the last chapter.
8. **Report** the page URL, with one line per scene as chapters: to the coordinator from a stage thread, then resolve; in the review report from a Review thread.

## Spoken script

- Say names as a person would: "the order history model", never `order_history_v1`. Identifiers live on screen only.
- No symbols in spoken text: write "then", "to", "per", never `->`, `/`, `_`, `~`.
- Round numbers aloud ("about seventy-one thousand rows"); exact figures go on screen.
- Captions show the spoken words, so they inherit these rules.

## Voice

- Model: **Kokoro-82M** via `kokoro-onnx` (Apache-2.0, CPU, about 3x realtime). Prerequisites: `pip install kokoro-onnx soundfile`, weights `kokoro-v1.0.onnx` and `voices-v1.0.bin` from the kokoro-onnx GitHub release in `/opt/kokoro/` (about 5 s on a fresh container). Piper sounds robotic at its 22 kHz medium voices; use it only as fallback.
- **Pronunciation**, when the language is English: espeak is context-blind. `voice.py` fixes "typed" (/taipd/, want /taipt/) and "CI" ("sigh", want "see eye"). Watch for "lives" as a verb, "read" in the past tense (said /riːd/: rephrase), a lone "a", and heteronyms read and lead. Fix in `FIXES` (phonemes) or `WORDS` (spelling), or rephrase when that is simpler.
- A new misread, or any kit fix, goes back into this skill's `scripts/` in a plugin PR; never rewrite the kit from scratch.
- `voice.py` synthesizes all scenes in one process: Kokoro runs about 4x realtime on 4 CPUs, so 2 minutes of voice takes about 30 s.
- `voice.py` puts 0.6 s of silence between scenes, 0.3 s between sentences, and masters to `loudnorm=I=-16:TP=-1.5`, 48 kHz. Never peak-normalize to 0 dB.

## Diagrams and layout

- A diagram earns its place by showing a relation the narration names. **Isometric by default**: one world, one projection. Numbers, code and lists stay flat cards.
- **Arrows** run on the ground between block footprints (the kit draws them orthogonal, with a ground-triangle head, drawn in as the narration names the relation). Space blocks at least one block-width apart.
- **Labels** in screen space: above the back corner (the kit's default), centred on a top face that fits, or below the front corner `P(x+w, y+d)` (use this under a branch block); never crossing another block. Branches (fail paths, held files) are arrows to their own block, not floating text.
- One focal element per scene; the eye lands there first. At most one side panel; code at most 8 lines, at least 24 px. Minimums (1920x1080): body 24 px, labels 18 px, contrast 4.5:1. One accent per scene, plus at most one highlight.
- Reserve the bottom 180 px for captions; nothing else enters it. Captions: at most 2 lines, 42 characters a line. Scenes cross-fade (300 ms); no empty frames between scenes.

## Review gate

- Every claim in the input appears; nothing appears that the input lacks.
- No text under 18 px; no token outside the design system.
- Every arrow touches both its blocks and points the right way.
- Nothing overlaps the caption band, another label or another block.
- Loudness -16 LUFS +/-1, true peak at most -1 dBTP (`ffmpeg -af ebur128`).
- Length 60-120 s, or longer for a slice that needs it to cover each of its stories; length alone never fails a slice's walkthrough. Every scene at least 4 s.
- Each scene's picture changes when the narration says it does (check 3 scene starts).
