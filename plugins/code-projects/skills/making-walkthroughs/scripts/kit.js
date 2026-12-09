// Walkthrough scene kit. Page sets window.TIMELINE (from voice.py) and calls scene(id, build);
// build(g) draws into SVG group g and returns update(t, dur), t in seconds into the scene.
const NS = "http://www.w3.org/2000/svg", W = 1920, H = 1080, CAPTION_BAND = 180, FADE = 0.3;
const svg = document.querySelector("svg"), builds = {};
// Every colour role, radius and page margin comes from the page's design-system tokens; an unfilled one fails loudly.
const designToken = (name) => {
  const value = getComputedStyle(document.documentElement).getPropertyValue(name).trim();
  if (!value) throw new Error(`design token ${name} is unfilled in scenes.html`);
  return value;
};
// A length token may be in any CSS unit; the browser resolves it to px.
const lengthInPx = (name) => {
  const probe = document.createElement("i"); designToken(name);
  probe.style.cssText = `position:absolute;width:var(${name})`; document.body.appendChild(probe);
  const px = probe.getBoundingClientRect().width; probe.remove(); return px;
};
const CARD_RADIUS = lengthInPx("--radius"), PAGE_MARGIN = lengthInPx("--margin");
const el = (tag, attrs, parent) => {
  const e = document.createElementNS(NS, tag);
  for (const k in attrs) e.setAttribute(k, attrs[k]);
  if (tag === "text") e.textContent = attrs.text ?? "";
  parent?.appendChild(e); return e;
};
const ramp = (t, from, len = 0.6) => Math.max(0, Math.min(1, (t - from) / len));
// Isometric world fitted into a screen rect (default: everything above the caption band).
function isoWorld(blocks, rect = { x: 120, y: 160, w: W - 240, h: H - CAPTION_BAND - 220 }) {
  const iso = (x, y, z) => [(x - y) * 0.866, (x + y) * 0.5 - z];
  const pts = blocks.flatMap(b => [[b.x, b.y, 0], [b.x + b.w, b.y, 0], [b.x, b.y + b.d, 0],
    [b.x + b.w, b.y + b.d, 0], [b.x, b.y, b.h]].map(p => iso(...p)));
  const [u0, v0] = [Math.min(...pts.map(p => p[0])), Math.min(...pts.map(p => p[1]))];
  const [u1, v1] = [Math.max(...pts.map(p => p[0])), Math.max(...pts.map(p => p[1]))];
  const s = Math.min(rect.w / (u1 - u0), rect.h / (v1 - v0));
  const ox = rect.x + (rect.w - (u1 - u0) * s) / 2, oy = rect.y + (rect.h - (v1 - v0) * s) / 2;
  return (x, y, z = 0) => { const [u, v] = iso(x, y, z); return [ox + (u - u0) * s, oy + (v - v0) * s]; };
}
const poly = (pts) => pts.map(p => p.join(",")).join(" ");
// A fill may be a colour role such as "var(--accent)" in any CSS colour syntax; shade() needs hex,
// so paint its computed style on one canvas pixel and read the sRGB bytes back.
const pixel = document.createElement("canvas").getContext("2d", { willReadFrequently: true });
const colorAsHex = (color) => {
  const role = color.match(/^var\((--[\w-]+)\)$/); if (role) designToken(role[1]);
  const probe = document.createElement("i"); probe.style.color = color; document.body.appendChild(probe);
  pixel.clearRect(0, 0, 1, 1); pixel.fillStyle = getComputedStyle(probe).color; probe.remove();
  pixel.fillRect(0, 0, 1, 1);
  return "#" + [...pixel.getImageData(0, 0, 1, 1).data.slice(0, 3)].map(c => c.toString(16).padStart(2, "0")).join("");
};
const shade = (hex, f) => "#" + hex.slice(1).match(/../g).map(c =>
  Math.round(parseInt(c, 16) * f).toString(16).padStart(2, "0")).join("");
// Blocks: {x,y,w,d,h,fill,label}. Draws in x+y+w+d order; returns one group per block for fades.
function blocks(g, P, list) {
  return [...list].sort((a, b) => Math.round(a.x + a.y + a.w + a.d) - Math.round(b.x + b.y + b.w + b.d))
    .map(b => {
      const bg = el("g", {}, g), { x, y, w, d, h } = b, fill = colorAsHex(b.fill);
      el("polygon", { points: poly([P(x + w, y, 0), P(x + w, y + d, 0), P(x + w, y + d, h), P(x + w, y, h)]), fill: shade(fill, 0.78) }, bg);
      el("polygon", { points: poly([P(x, y + d, 0), P(x + w, y + d, 0), P(x + w, y + d, h), P(x, y + d, h)]), fill: shade(fill, 0.88) }, bg);
      el("polygon", { points: poly([P(x, y, h), P(x + w, y, h), P(x + w, y + d, h), P(x, y + d, h)]), fill }, bg);
      if (b.label) { const [lx, ly] = P(x, y, h); // above the back corner
        el("text", { x: lx, y: ly - 18, "text-anchor": "middle", class: "label", text: b.label }, bg); }
      b.group = bg; return b;
    });
}
// Ground arrow from block a to block b: orthogonal in world, x leg then y leg, triangle head.
function arrow(g, P, a, b, { color = "var(--ink)", gap = 0.25 } = {}) {
  const ca = [a.x + a.w / 2, a.y + a.d / 2], cb = [b.x + b.w / 2, b.y + b.d / 2];
  const sx = Math.sign(cb[0] - ca[0]), sy = Math.sign(cb[1] - ca[1]);
  const back = (blk) => Math.min(blk.h, blk.d / 2); // end at a hidden (back) face: clear its height
  const pts = [], straightX = Math.abs(cb[1] - ca[1]) < Math.min(a.d, b.d) / 2;
  if (straightX) { const yy = (ca[1] + cb[1]) / 2;
    pts.push([sx > 0 ? a.x + a.w + gap : a.x - gap - back(a), yy], [sx > 0 ? b.x - gap - back(b) : b.x + b.w + gap, yy]);
  } else if (sx === 0) { const xx = ca[0];
    pts.push([xx, sy > 0 ? a.y + a.d + gap : a.y - gap - back(a)], [xx, sy > 0 ? b.y - gap - back(b) : b.y + b.d + gap]);
  } else { pts.push([sx > 0 ? a.x + a.w + gap : a.x - gap - back(a), ca[1]], [cb[0], ca[1]],
    [cb[0], sy > 0 ? b.y - gap - back(b) : b.y + b.d + gap]); }
  const [e, f] = [pts.at(-1), pts.at(-2)], L = Math.hypot(e[0] - f[0], e[1] - f[1]);
  const [dx, dy] = [(e[0] - f[0]) / L, (e[1] - f[1]) / L], hl = 0.35, hw = 0.2;
  pts[pts.length - 1] = [e[0] - dx * hl, e[1] - dy * hl]; // line stops at the head's base; the tip sits at the gap
  const scr = pts.map(p => P(p[0], p[1], 0));
  const line = el("polyline", { points: poly(scr), fill: "none", stroke: color, "stroke-width": 4, "stroke-linejoin": "round" }, g);
  const len = scr.slice(1).reduce((s, p, i) => s + Math.hypot(p[0] - scr[i][0], p[1] - scr[i][1]), 0);
  line.setAttribute("stroke-dasharray", len);
  const [bx, by] = pts.at(-1);
  const head = el("polygon", { fill: color, points: poly([P(...e),
    P(bx - dy * hw, by + dx * hw), P(bx + dy * hw, by - dx * hw)]) }, g);
  return (p) => { line.setAttribute("stroke-dashoffset", len * (1 - p)); head.style.opacity = p >= 1 ? 1 : 0; };
}
// Flat card for numbers, code and lists.
function card(g, { x, y, w, h, fill = "var(--surface)" }) { return el("rect", { x, y, width: w, height: h, rx: CARD_RADIUS, fill }, g); }
function scene(id, build) { builds[id] = build; }
let updates;
function init() {
  updates = TIMELINE.scenes.map(s => { const g = el("g", { id: s.id }, svg); return { s, g, update: builds[s.id](g) }; });
}
window.seek = (T) => {
  if (!updates) init();
  for (const { s, g, update } of updates) {
    const t = T - s.start, end = s.start + s.dur;
    const o = Math.min(ramp(T, s.start - FADE / 2, FADE), 1 - ramp(T, end - FADE / 2, FADE));
    g.style.opacity = s.start === 0 && T < FADE ? 1 : o;
    if (o > 0) update(Math.max(0, t), s.dur);
  }
};
