/*
Lanterns: paper lights let go on a slow river.
The river is a plane in perspective and every lantern has its own place on it.
They are folded paper by day; the candles are lit at dusk, and each one draws a
broken line of light on the water under it.
Colours: 0 high sky, 1 low sky, 2 far shore, 3 deep water, 4 paper, 5 candle.
---
title = "Lanterns"
summary = "Paper lanterns drifting down a river, lit when the evening comes."
bake = true
fps = 24

[[palette]]
id = "first-light"
title = "First Light"
day = ["#86abc8", "#eadfcb", "#5f7f80", "#3d6a78", "#fff6e4", "#ffd79a"]
dusk = ["#2f3566", "#e8896e", "#2a2744", "#1d2348", "#ffdcae", "#ff9a3c"]
night = ["#040714", "#141d3e", "#060a18", "#050a1a", "#ffd7a0", "#ff8a2a"]

[[palette]]
id = "plum"
title = "Plum"
day = ["#b3a5cf", "#f7dfe0", "#7d6a86", "#6a5f8c", "#fff4f2", "#ffd9b8"]
dusk = ["#46286a", "#f2789a", "#34183f", "#2a1444", "#ffd3c8", "#ff7f6a"]
night = ["#0b0418", "#2c1442", "#0d0616", "#0a0518", "#ffc9c0", "#ff6f5a"]

[[palette]]
id = "bamboo"
title = "Bamboo"
day = ["#a9c6b4", "#f0efd2", "#5d7f5a", "#40705e", "#fffbe6", "#ffe58f"]
dusk = ["#1f4a4c", "#dda66a", "#15312a", "#113030", "#ffe9b4", "#ffb93f"]
night = ["#020d0e", "#0b2c2a", "#04110d", "#03110f", "#ffe7ac", "#ffae30"]
*/

const LINE: f32 = 0.30;
const MANY: i32 = 22;

fn shore(x: f32) -> f32 {
  let hill = 0.10 + 0.085 * noise(vec2f(x * 0.8 + 2.0, 1.0)) + 0.10 * smoothstep(0.3, 1.7, abs(x + 0.2));
  let trees = 0.035 * abs(noise(vec2f(x * 9.0, 3.0))) + 0.022 * abs(noise(vec2f(x * 23.0, 5.0))) + 0.012 * noise(vec2f(x * 60.0, 8.0));
  return hill + trees;
}

/* The far shore: x cover, y how far below its top, z a second, paler ridge. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let up = p.y - LINE;
  let near = shore(p.x) - up;
  let far = 0.20 + 0.10 * noise(vec2f(p.x * 0.55 + 9.0, 4.0)) + 0.02 * noise(vec2f(p.x * 4.0, 6.0)) - up;
  let leaves = soft_fbm(p * vec2f(30.0, 36.0), 3);
  return vec4f(smoothstep(-pixel(), pixel(), near), near, smoothstep(-0.004, 0.004, far), leaves);
}

fn moon_at() -> vec2f { return vec2f(sun_x() * aspect() * 0.6, LINE + 0.10 + 0.56 * abs(sun_y())); }

fn above(p: vec2f, sharp: f32) -> vec3f {
  let up = saturate1((p.y - LINE) / (1.0 - LINE));
  var colour = mix(tone(1), tone(0), smoothstep(0.0, 1.0, pow(up, 0.7)));
  let d = distance(p, moon_at());
  let disc = mix(vec3f(1.0, 0.98, 0.92), vec3f(0.86, 0.90, 1.0), night());
  colour = mix(colour, disc, 0.36 * exp(-d * 3.2) * mix(1.0, 0.45, night()));
  return mix(colour, disc, sharp * smoothstep(0.046 + pixel(), 0.046 - pixel(), d));
}

fn land(colour: vec3f, b: vec4f) -> vec3f {
  var out = mix(colour, mix(tone(2), tone(1), 0.62), b.z);
  let leaf = tone(2) * (0.72 + 0.60 * b.w * smoothstep(0.12, 0.0, b.y));
  return mix(out, mix(leaf, tone(1), 0.20 * smoothstep(0.03, 0.18, b.y)), b.x);
}

struct Light { at: vec2f, size: f32, seed: vec2f, lit: f32 }

fn light(i: i32) -> Light {
  let r = hash22(vec2f(f32(i), 11.0));
  let s = hash22(vec2f(f32(i), 29.0));
  let t = seconds();
  /* Depth runs evenly on the picture, and the current is the same speed on the water for all. */
  let row = (f32(i) + 0.25 + 0.5 * r.y) / f32(MANY);
  let z = 1.0 / mix(0.115, 1.0, pow(row, 1.25));
  let wide = aspect() * z + 0.8;
  let x = (fract(r.x + s.x * 3.0 + t * 0.013 / wide) * 2.0 - 1.0) * wide + 0.10 * sin(t * 0.11 + r.y * 40.0);
  let y = LINE - 1.12 / z + 0.004 * sin(t * 0.7 + r.x * 30.0) / z;
  let glow = smoothstep(0.0, 0.5, (1.0 - day()) * 1.6 - 0.55 * s.y) * (0.88 + 0.12 * noise(vec2f(t * 1.1, f32(i) * 7.0)));
  return Light(vec2f(x / z, y), 0.155 / z, s, glow);
}

/* The paper body, wider at the top, with four ribs and an open flame inside. */
fn body(q: vec2f, l: Light) -> vec4f {
  let tilt = turn(0.05 * sin(seconds() * 0.5 + l.seed.x * 20.0));
  let u = tilt * q;
  let half = 0.36 + 0.07 * u.y;
  let e = pixel() / l.size;
  let d = max(abs(u.x) - half, abs(u.y - 0.52) - 0.48);
  let corner = 0.05;
  let round_ = length(max(vec2f(abs(u.x) - half, abs(u.y - 0.52) - 0.48) + corner, vec2f(0.0))) - corner;
  let cover = smoothstep(e, -e, max(d, round_));
  if (cover <= 0.0) { return vec4f(0.0); }
  let across = u.x / half;
  let split = 0.24 + 0.10 * (l.seed.y - 0.5);
  let face = select(0.80, 1.0, across < split);
  let rib = smoothstep(0.030 + e, 0.012, abs(across - split)) + smoothstep(0.05, 0.01, abs(u.y - 0.97)) + smoothstep(0.05, 0.01, abs(u.y - 0.08));
  let paper = tone(4) * mix(0.90, 0.32, night()) * face * mix(1.0, 0.80, dusk());
  let flame = exp(-dot((u - vec2f(0.0, 0.30)) * vec2f(2.3, 1.7), (u - vec2f(0.0, 0.30)) * vec2f(2.3, 1.7)));
  let warm = mix(tone(5), tone(4), 0.25 + 0.65 * flame) * (0.55 + 0.75 * flame) * mix(0.86, 1.0, face);
  var colour = mix(paper, warm, l.lit);
  colour *= 1.0 - 0.34 * min(rib, 1.0);
  return vec4f(colour, cover);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let e = pixel();
  var colour: vec3f;
  let wet = p.y < LINE;
  if (!wet) {
    colour = above(p, 1.0);
    if (night() > 0.0) { colour += vec3f(0.9, 0.94, 1.0) * stars(p) * night() * smoothstep(LINE + 0.1, 0.8, p.y); }
    colour = land(colour, baked(uv));
  } else {
    let z = 1.12 / max(LINE - p.y, 0.012);
    let w = vec2f(p.x * z, z);
    let fade = exp(-z * 0.075);
    let a = noised(vec2f(w.x * 0.9 - t * 0.05, w.y * 2.1 + t * 0.09));
    let b = noised(vec2f(w.x * 2.3 + t * 0.07, w.y * 5.2 - t * 0.12));
    let slope = (a.yz * 0.6 + b.yz * 0.4) * fade;
    let bounce = vec2f(p.x + slope.x * 0.010, 2.0 * LINE - p.y + slope.y * 0.030);
    let there = vec2f(uv.x + slope.x * 0.004, uv.y - 2.0 * (LINE - p.y) * 0.5 - slope.y * 0.014);
    let view = land(above(bounce, 0.0), baked(vec2f(there.x, max(there.y, 0.002))));
    let steep = saturate1((LINE - p.y) / (LINE + 1.0));
    colour = mix(view, tone(3), 0.22 + 0.58 * pow(steep, 0.6));
    colour += tone(1) * 0.055 * slope.y * day();
    let glint = exp(-pow((p.x - moon_at().x + slope.x * 0.05) * 9.0, 2.0)) * smoothstep(0.10, 0.75, b.z * 0.55 + 0.35 * a.z);
    colour += mix(vec3f(1.0, 0.96, 0.88), vec3f(0.72, 0.80, 1.0), night()) * glint * fade * mix(0.34, 0.20, night()) * smoothstep(-0.05, 0.25, abs(sun_y()));
    /* Lights on the water: a warm pool around each one and a broken line towards you. */
    for (var i = 0; i < MANY; i++) {
      let l = light(i);
      let q = (p - l.at) / l.size;
      if (l.lit <= 0.0 || abs(q.x) > 3.2 || q.y > 1.6 || q.y < -5.2) { continue; }
      let pool = exp(-dot(q * vec2f(0.95, 2.1), q * vec2f(0.95, 2.1)) * 0.9);
      let bent = q.x + slope.x * 0.42 * (0.3 + abs(q.y));
      let streak = exp(-bent * bent * 6.5) * smoothstep(0.1, -0.25, q.y) * exp(q.y * 0.72) * saturate1(0.72 + 1.1 * slope.y);
      colour += tone(5) * l.lit * (0.17 * pool + 0.62 * streak) * smoothstep(3.2, 2.2, abs(q.x)) * smoothstep(-5.2, -4.0, q.y);
    }
  }
  /* Mist over the far water. */
  let mist = exp(-pow((p.y - LINE + 0.01) * 15.0, 2.0)) * (0.35 + 0.65 * soft(vec2f(p.x * 1.6 - t * 0.012, t * 0.01)));
  colour = mix(colour, tone(1), 0.42 * mist);
  for (var i = 0; i < MANY; i++) {
    let l = light(i);
    let q = (p - l.at) / l.size;
    if (abs(q.x) > 1.9 || q.y > 2.3 || q.y < -1.3) { continue; }
    let halo = q - vec2f(0.0, 0.45);
    colour += tone(5) * l.lit * 0.15 * exp(-dot(halo, halo) * 1.5) * smoothstep(1.9, 1.2, abs(q.x)) * smoothstep(-1.3, -0.5, q.y);
    if (q.y < 0.05) {
      let mirror = body(vec2f(q.x + 0.03 * sin(q.y * 14.0 + t * 1.3), -q.y * 1.05), l);
      colour = mix(colour, mix(mirror.rgb, tone(3), 0.45), mirror.a * 0.62 * smoothstep(-1.0, 0.0, q.y));
    }
    let own = body(q, l);
    colour = mix(colour, own.rgb, own.a);
    let foot = smoothstep(e / l.size, -e / l.size, max(abs(q.x) - 0.44, abs(q.y - 0.02) - 0.045));
    colour = mix(colour, tone(2) * mix(0.75, 0.45, night()) + tone(5) * 0.12 * l.lit, foot);
  }
  return colour;
}
