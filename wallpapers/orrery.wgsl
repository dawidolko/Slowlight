/*
Orrery: the planets on their rings, where one second is one day.
Their years have the true proportions, so the inner ones overtake and the outer
ones hardly move. By day the machine is drawn on paper, at night it glows.
Colours: 0 ground, 1 ground in the corners, 2 lines, 3 planets, 4 sun, 5 accent.
---
title = "Orrery"
summary = "Eight planets on their rings, where one second is one day."
fps = 20

[[palette]]
id = "brass"
title = "Brass"
day = ["#f4efe2", "#e2d8c2", "#8d7b5c", "#b08544", "#d98a2b", "#3f5b66"]
dusk = ["#4a3a4c", "#2d2436", "#c39a72", "#d9a45f", "#ffc272", "#e0785a"]
night = ["#0c1220", "#05080f", "#5d6a80", "#c9a56a", "#ffd993", "#7fb0c8"]

[[palette]]
id = "midnight-ink"
title = "Midnight Ink"
day = ["#eef2f5", "#d3dde6", "#6f88a0", "#335a80", "#e0a23a", "#b0455a"]
dusk = ["#2f3b66", "#1c2344", "#8fa0cc", "#b7c4ea", "#ffc98c", "#f08a8a"]
night = ["#060b1c", "#02040c", "#3f5688", "#a9c0f0", "#ffe6b8", "#d86a7c"]

[[palette]]
id = "clay"
title = "Clay"
day = ["#f3e3d6", "#e3c6b2", "#a3705a", "#a9492f", "#e8a13c", "#4b6358"]
dusk = ["#5c2f33", "#3a1d25", "#d08a70", "#ee9a70", "#ffce7c", "#8fb09a"]
night = ["#150b0f", "#090507", "#70454a", "#dd8a68", "#ffd08a", "#86a894"]
*/

const TILT: f32 = 0.46;

fn centre() -> vec2f { return vec2f(0.30 * aspect(), -0.04); }

/* Radius of the ring, size of the planet, days of its year. */
fn planet(i: i32) -> vec3f {
  switch i {
    case 0: { return vec3f(0.235, 0.0125, 87.97); }
    case 1: { return vec3f(0.350, 0.0205, 224.70); }
    case 2: { return vec3f(0.485, 0.0225, 365.26); }
    case 3: { return vec3f(0.620, 0.0165, 686.98); }
    case 4: { return vec3f(0.855, 0.0560, 4332.6); }
    case 5: { return vec3f(1.125, 0.0460, 10759.0); }
    case 6: { return vec3f(1.380, 0.0320, 30688.0); }
    default: { return vec3f(1.620, 0.0310, 60182.0); }
  }
}

fn on_ring(r: f32, a: f32) -> vec2f { return r * vec2f(cos(a), TILT * sin(a)); }

fn ball(colour: vec3f, p: vec2f, at: vec2f, size: f32, tint: vec3f, band: f32) -> vec3f {
  let d = p - at;
  let l = length(d) / size;
  let e = pixel() / size;
  let cover = smoothstep(1.0 + e, 1.0 - e, l);
  if (cover <= 0.0) { return colour; }
  let n = vec3f(d / size, sqrt(max(1.0 - l * l, 0.0)));
  let to_sun = normalize(vec3f(-at.x, -at.y / TILT * 0.5, 0.22));
  let lit = smoothstep(-0.25, 0.85, dot(n, to_sun));
  let stripes = 1.0 + band * 0.16 * sin(n.y * 13.0 + n.x * 2.0);
  let body = mix(mix(tint * 0.20, tone(1), 0.18), tint * stripes, lit) + tone(4) * 0.14 * lit * lit;
  return mix(colour, body, cover);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let q = turn(0.21) * (p - centre());
  let far = length(p / vec2f(aspect(), 1.0));
  var colour = mix(tone(0), tone(1), smoothstep(0.25, 1.35, far));
  colour *= 1.0 + 0.016 * noise(p * 60.0) + 0.020 * noise(p * 5.0);
  let dark = night() + 0.35 * dusk();
  if (dark > 0.0) { colour += tone(2) * stars(p) * 0.75 * dark; }

  let flat = vec2f(q.x, q.y / TILT);
  let r = length(flat);
  let angle = atan2(flat.y, flat.x);
  let slope = max(length(vec2f(flat.x, flat.y / TILT)) / max(r, 0.001), 1.0);

  /* A scale around the machine, with a long mark for every hour of a day. */
  let mark = abs(fract(angle / TAU * 24.0) - 0.5);
  let small = abs(fract(angle / TAU * 96.0) - 0.5);
  let ring_ = (r - 1.86) / slope;
  let short = smoothstep(0.014, 0.011, abs(ring_)) * step(0.488, small);
  let ticks = max(step(0.494, mark) * smoothstep(0.030, 0.026, abs(ring_)), short * 0.6);
  colour = mix(colour, tone(2), 0.55 * ticks);

  var front = colour;
  for (var i = 0; i < 8; i++) {
    let orbit = planet(i);
    let a = t * TAU / orbit.z + f32(i) * 2.399 + 0.6;
    let gap = abs(r - orbit.x) / slope;
    let line = smoothstep(0.0011 + pixel() * 0.9, 0.0002, gap);
    /* The ring is stronger behind the planet, like a trail. */
    let behind = fract((a - angle) / TAU);
    let trail = exp(-behind * 5.5);
    front = mix(front, mix(tone(2), tone(5), 0.55 * trail * step(1.5, f32(i)) * step(f32(i), 2.5)), line * (0.34 + 0.62 * trail));
  }

  let d = length(q);
  let breath = 1.0 + 0.015 * sin(t * 0.35);
  front += tone(4) * (0.22 * exp(-d * 7.0) + 0.10 * exp(-d * 2.4)) * mix(0.25, 1.0, dark) * breath;
  front = mix(front, tone(4), 0.16 * exp(-d * 9.0) * (1.0 - dark));
  let core = smoothstep(0.092 + pixel(), 0.092 - pixel(), d);
  let grain_ = noise(q * 22.0 + t * 0.03) * 0.5 + noise(q * 47.0 - t * 0.05) * 0.3;
  front = mix(front, tone(4) * (1.02 + 0.16 * grain_ - 0.32 * smoothstep(0.03, 0.095, d)), core);

  for (var i = 0; i < 8; i++) {
    let orbit = planet(i);
    let a = t * TAU / orbit.z + f32(i) * 2.399 + 0.6;
    let at = on_ring(orbit.x, a);
    if (distance(q, at) > orbit.y * 3.4) { continue; }
    var tint = tone(3);
    if (i == 2) { tint = tone(5); }
    if (i == 1 || i == 5) { tint = mix(tone(3), tone(4), 0.45); }
    if (i == 3) { tint = mix(tone(3), vec3f(0.62, 0.12, 0.05), 0.5); }
    if (i > 5) { tint = mix(tone(3), tone(5), 0.6); }
    front = mix(front, tone(1) * 0.5, 0.30 * (1.0 - dark) * smoothstep(1.7, 0.8, length((q - at - vec2f(0.008, -0.012)) / orbit.y)));
    if (i == 5) {
      let s = turn(-0.35) * (q - at) / orbit.y;
      let e = length(vec2f(s.x, s.y * 3.1));
      let band = smoothstep(1.35, 1.42, e) * smoothstep(2.25, 2.18, e) * (0.65 + 0.35 * step(0.06, abs(e - 1.86)));
      let over = step(s.y, 0.0);
      front = mix(front, tint * 0.9, band * (1.0 - over) * 0.85);
      front = ball(front, q, at, orbit.y, tint, 1.0);
      front = mix(front, tint * 1.05, band * over * 0.9);
      continue;
    }
    front = ball(front, q, at, orbit.y, tint, step(3.5, f32(i)));
    if (i == 2) {
      let moon = at + orbit.y * 2.35 * vec2f(cos(t * TAU / 27.32), 0.5 * sin(t * TAU / 27.32));
      front = ball(front, q, moon, 0.0062, mix(tone(2), vec3f(0.8), 0.4), 0.0);
    }
  }
  return front;
}
