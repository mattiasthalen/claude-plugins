# usage: python voice.py script.json out/ --voice V --lang L --speed S  -> out/voice.wav, out/timeline.json
# script.json: [{"id":"s1","lines":["Sentence one.","Sentence two."]}, ...]
# --voice, --lang and --speed come from the project's walkthrough setting; there are no defaults.
import argparse, json, subprocess, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
from kokoro_onnx.tokenizer import Tokenizer
parser = argparse.ArgumentParser()
parser.add_argument("script"); parser.add_argument("out")
parser.add_argument("--voice", required=True, help="Kokoro voice name")
parser.add_argument("--lang", required=True, help="Kokoro language code")
parser.add_argument("--speed", required=True, type=float)
args = parser.parse_args()
LANG, VOICE, SPEED, SR = args.lang, args.voice, args.speed, 24000
APPLY_ENGLISH_FIXES = LANG.lower().startswith("en")  # FIXES and WORDS are English misreads
FIXES = {"tˈaɪpd": "tˈaɪpt"}  # phoneme fixes; add new misreads here
WORDS = {"CI": "C I"}  # spelling fixes, applied before phonemizing
k, tok = Kokoro("/opt/kokoro/kokoro-v1.0.onnx", "/opt/kokoro/voices-v1.0.bin"), Tokenizer()
script, out = json.load(open(args.script)), args.out
gap = lambda s: np.zeros(int(SR * s), dtype=np.float32)
audio, t, scenes, cues = [], 0.0, [], []
for i, sc in enumerate(script):
    start = t
    for j, line in enumerate(sc["lines"]):
        said = " ".join(WORDS.get(w, w) for w in line.split()) if APPLY_ENGLISH_FIXES else line
        ph = tok.phonemize(said, LANG)
        for bad, good in (FIXES.items() if APPLY_ENGLISH_FIXES else ()):
            ph = ph.replace(bad, good)
        print(f"{sc['id']}: {ph}")  # read every line: fix misreads above
        a, _ = k.create(ph, voice=VOICE, speed=SPEED, lang=LANG, is_phonemes=True)
        chunks, cur = [], ""  # captions: 2 lines of 42 chars at most per cue
        for w in line.split():
            if cur and len(cur) + 1 + len(w) > 84: chunks.append(cur); cur = w
            else: cur = f"{cur} {w}".strip()
        chunks.append(cur)
        c0 = t
        for ch in chunks:
            d = len(a) / SR * len(ch) / len(line)
            cues.append({"start": round(c0, 3), "end": round(c0 + d, 3), "text": ch}); c0 += d
        audio += [a]; t += len(a) / SR
        if j < len(sc["lines"]) - 1:
            audio += [gap(0.3)]; t += 0.3
    audio += [gap(0.6)]; t += 0.6
    scenes.append({"id": sc["id"], "start": round(start, 3), "dur": round(t - start, 3)})
sf.write(f"{out}/raw.wav", np.concatenate(audio), SR)
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f"{out}/raw.wav", "-af",
                "loudnorm=I=-16:TP=-1.5", "-ar", "48000", f"{out}/voice.wav"], check=True)
json.dump({"scenes": scenes, "cues": cues, "duration": round(t, 3)}, open(f"{out}/timeline.json", "w"))
ts = lambda s: f"{int(s//3600):02}:{int(s%3600//60):02}:{int(s%60):02},{int(s%1*1000):03}"
open(f"{out}/captions.srt", "w").write("".join(
    f"{n}\n{ts(c['start'])} --> {ts(c['end'])}\n{c['text']}\n\n" for n, c in enumerate(cues, 1)))
open(f"{out}/captions.vtt", "w").write("WEBVTT\n\n" + "".join(
    f"{ts(c['start']).replace(',', '.')} --> {ts(c['end']).replace(',', '.')}\n{c['text']}\n\n" for c in cues))
