// usage: node render.js scenes.html out/ [fps=30]  -> out/walkthrough.mp4 (needs out/voice.wav, out/timeline.json)
const { chromium } = require("playwright"), { spawn, execFileSync } = require("child_process");
const { readFileSync, writeFileSync } = require("fs"), { cpus } = require("os"), { resolve } = require("path");
(async () => {
const [page, out, fps = 30] = process.argv.slice(2);
const { duration } = JSON.parse(readFileSync(`${out}/timeline.json`));
const frames = Math.ceil(duration * fps), workers = Math.min(cpus().length, 8), per = Math.ceil(frames / workers);
const browser = await chromium.launch();
async function chunk(i) {
  const p = await browser.newPage({ viewport: { width: 1920, height: 1080 } });
  await p.goto("file://" + resolve(page)); await p.evaluate(() => document.fonts.ready);
  const ff = spawn("ffmpeg", ["-y", "-loglevel", "error", "-f", "image2pipe", "-framerate", `${fps}`, "-i", "-",
    "-c:v", "libx264", "-crf", "18", "-pix_fmt", "yuv420p", `${out}/chunk${i}.mp4`]);
  for (let f = i * per; f < Math.min(frames, (i + 1) * per); f++) {
    await p.evaluate((t) => seek(t), f / fps);
    if (!ff.stdin.write(await p.screenshot())) await new Promise(r => ff.stdin.once("drain", r));
  }
  ff.stdin.end(); await new Promise(r => ff.on("close", r));
}
await Promise.all([...Array(workers).keys()].map(chunk)); await browser.close();
writeFileSync(`${out}/chunks.txt`, [...Array(workers).keys()].map(i => `file 'chunk${i}.mp4'`).join("\n"));
execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", `${out}/chunks.txt`, "-i", `${out}/voice.wav`,
  "-c:v", "copy", "-c:a", "aac", "-ar", "48000", "-b:a", "192k", "-shortest", `${out}/walkthrough.mp4`]);
execFileSync("ffmpeg", ["-y", "-loglevel", "error", "-i", `${out}/walkthrough.mp4`, "-vf", "fps=1,scale=480:-1,tile=8x8", "-frames:v", "1", `${out}/contact.png`]);
})();
