/*
Kelp: a forest under water, with the light of the surface falling through it.
Three depths of stalks bend with one slow current. By day shafts of sun move
between them; at night drifting plankton lights up where the water is stirred.
Colours: 0 deep water, 1 water near the surface, 2 far kelp, 3 near kelp, 4 light, 5 plankton.
---
title = "Kelp"
summary = "A kelp forest bending in the current, lit from above and glowing at night."
fps = 24

[[palette]]
id = "pacific"
title = "Pacific"
day = ["#06394a", "#5fc0bf", "#3f7f5c", "#4f6a1e", "#fff6cf", "#d8fff0"]
dusk = ["#141f3f", "#a8788a", "#4b4f5e", "#3a3420", "#ffc48c", "#ffd8a8"]
night = ["#01060d", "#0b2c40", "#08202a", "#030c10", "#5f9cc0", "#5cf0e0"]

[[palette]]
id = "amber-forest"
title = "Amber Forest"
day = ["#143c3a", "#b8c98a", "#8a7a34", "#8c5a16", "#fff2b8", "#fff4c8"]
dusk = ["#2a1a26", "#d98a5c", "#6e4630", "#4a2614", "#ffcf80", "#ffcf90"]
night = ["#070608", "#2c2a2e", "#1c1a1a", "#0a0706", "#a89a78", "#ffc860"]

[[palette]]
id = "violet-reef"
title = "Violet Reef"
day = ["#1c2a5c", "#8fa8e0", "#5a5fa0", "#4a3478", "#f4ecff", "#ffd8f4"]
dusk = ["#22123a", "#c878a0", "#6a3a70", "#3a1a48", "#ffc4b0", "#ffb8d0"]
night = ["#04030e", "#1c1c4a", "#141238", "#070515", "#8080d8", "#d070ff"]
*/

fn current(y: f32, seed: f32, k: f32) -> f32 {
  let t = seconds();
  let free = y + 1.15;
  return free * (0.070 * sin(t * 0.21 + y * 1.3 + seed * 0.8) + 0.035 * sin(t * 0.34 - y * 2.4 + seed * 2.1) + 0.05) * mix(0.7, 1.15, k);
}

/* One depth of the forest: x cover, y light across the blade. */
fn stand(p: vec2f, k: f32) -> vec2f {
  let wide = mix(0.20, 0.52, k);
  let size = mix(0.45, 1.25, k);
  var out = vec2f(0.0);
  let soft_edge = pixel() + mix(0.0035, 0.0015, k) + 0.004 * smoothstep(0.75, 1.0, k);
  let base = floor(p.x / wide + k * 9.0);
  for (var j = -1; j <= 1; j++) {
    let id = base + f32(j);
    let r = hash22(vec2f(id, 10.0 + k * 40.0));
    let s = hash22(vec2f(id, 90.0 + k * 40.0));
    if (s.x < 0.22) { continue; }
    let root = (id - k * 9.0 + 0.2 + 0.6 * r.x) * wide;
    let tall = mix(0.15, 1.9, r.y);
    let x = p.x - root - current(p.y, r.x * 9.0, k);
    if (abs(x) > 0.30 * size || p.y > -1.0 + tall + 0.28 * size) { continue; }
    let fade = smoothstep(-1.0 + tall, -1.0 + tall - 0.25, p.y);
    out.x = max(out.x, smoothstep(soft_edge, -soft_edge, abs(x) - 0.0055 * size) * fade);
    let gap = 0.108 * size;
    let row = floor((p.y + 1.2) / gap + r.y);
    for (var i = -2; i <= 0; i++) {
      let n = row + f32(i);
      let h = hash22(vec2f(n + id * 13.0, 3.0));
      let at = (n - r.y + 0.5) * gap - 1.2;
      if (at > -1.0 + tall) { continue; }
      let side = select(1.0, -1.0, (n - 2.0 * floor(n * 0.5)) > 0.5);
      let shift = current(at, r.x * 9.0, k) - current(p.y, r.x * 9.0, k);
      var q = vec2f((x - shift) * side, p.y - at) / size;
      let wave_ = sin(seconds() * 0.45 + n * 1.1 + id) * 0.16;
      q = turn(-0.85 - 0.25 * h.x - wave_) * q;
      let long = 0.185 + 0.055 * h.y;
      let u = q.x / long;
      if (u < 0.0 || u > 1.0) { continue; }
      let curl = 0.022 * sin(u * 5.0 + h.x * 6.0 + seconds() * 0.38);
      let half = 0.030 * pow(sin(3.14159 * pow(u, 0.62)), 0.8) + 0.0010;
      let v = (q.y - curl) / half;
      let ruffle = 1.0 + 0.10 * sin(u * 38.0 + h.y * 9.0);
      let e = soft_edge / (half * size);
      let cover = smoothstep(1.0 * ruffle + e, 1.0 * ruffle - e, abs(v)) * smoothstep(1.0, 0.94, u);
      if (cover > out.x * 0.999 && cover > 0.0) {
        out = vec2f(cover, saturate1(0.52 + 0.34 * v * side + 0.18 * sin(u * 38.0 + h.y * 9.0) * abs(v) - 0.30 * smoothstep(0.12, 0.0, abs(v))));
      }
      let bladder = length((q - vec2f(0.004, 0.0)) / vec2f(0.013, 0.0085));
      let b = smoothstep(1.0 + e, 1.0 - e, bladder);
      if (b > 0.5) { out = vec2f(b, 0.86 - 0.4 * bladder); }
    }
  }
  return out;
}

fn shafts(p: vec2f) -> f32 {
  let t = seconds();
  let lean = -sun_x() * 0.55;
  let x = p.x - (p.y - 1.3) * lean;
  let a = soft(vec2f(x * 2.1 + t * 0.035, t * 0.045)) * soft(vec2f(x * 5.3 - t * 0.05, 4.0 + t * 0.06));
  return smoothstep(0.16, 0.62, a) * smoothstep(-1.25, 0.95, p.y);
}

fn school(p: vec2f) -> f32 {
  let t = seconds();
  let path = vec2f((fract(t / 170.0) * 2.8 - 1.4) * aspect(), 0.28 + 0.12 * sin(t * 0.05));
  let q = p - path;
  if (abs(q.x) > 0.48 || abs(q.y) > 0.24) { return 0.0; }
  var sum = 0.0;
  let cell_ = vec2f(0.082, 0.046);
  let base = floor(q / cell_);
  for (var i = 0; i < 9; i++) {
    let c = base + vec2f(f32(i % 3), f32(i / 3)) - 1.0;
    let r = hash22(c + 31.0);
    let at = (c + 0.1 + 0.8 * r) * cell_ + 0.004 * vec2f(sin(t * 0.9 + r.x * 9.0), cos(t * 0.7 + r.y * 9.0));
    if (length(at / vec2f(0.42, 0.19)) > 0.65 + 0.45 * r.y) { continue; }
    let d = (q - at) / 0.021;
    let bend = 0.10 * sin(t * 3.2 + r.x * 20.0) * smoothstep(0.3, -1.0, d.x);
    let half = 0.27 * sqrt(max(1.0 - d.x * d.x, 0.0)) * (1.0 + 0.4 * d.x);
    let tail = (0.05 + 0.75 * (-0.8 - d.x)) * step(d.x, -0.8) * step(-1.35, d.x);
    sum = max(sum, smoothstep(0.12, -0.05, abs(d.y - bend) - max(half, tail)));
  }
  return sum;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let up = saturate1((p.y + 1.0) * 0.5);
  var colour = mix(tone(0), tone(1), pow(up, 1.7));
  let sun_at = vec2f(sun_x() * aspect() * 0.55, 1.12);
  let d = distance(p, sun_at);
  colour = mix(colour, tone(4), 0.62 * exp(-d * 2.1) * mix(1.0, 0.45, night()));
  let ripple = soft(vec2f(p.x * 5.0 + t * 0.10, p.y * 26.0 - t * 0.16)) * soft(vec2f(p.x * 9.0 - t * 0.13, p.y * 34.0));
  colour = mix(colour, tone(4), smoothstep(0.18, 0.6, ripple) * smoothstep(0.86, 1.0, p.y) * 0.75 * mix(1.0, 0.4, night()));
  let ray = shafts(p);
  let sunny = mix(1.0, 0.30, night());

  let far = stand(p, 0.0);
  colour = mix(colour, mix(tone(2), mix(tone(0), tone(1), up), 0.62), far.x * 0.85);
  colour = mix(colour, tone(4), ray * 0.20 * sunny);
  colour = mix(colour, mix(tone(2) * 0.8, tone(4), 0.25), school(p) * 0.72);

  let middle = stand(p, 0.5);
  let mid_tone = mix(mix(tone(2), tone(3), 0.45) * (0.55 + 0.85 * middle.y), mix(tone(0), tone(1), up), 0.30);
  colour = mix(colour, mid_tone + tone(4) * 0.10 * middle.y * up * sunny, middle.x);
  colour = mix(colour, tone(4), ray * 0.15 * sunny);

  let near = stand(p, 1.0);
  let shine = near.y * (0.25 + 0.75 * up);
  let near_tone = tone(3) * (0.30 + 0.95 * shine) + tone(4) * 0.22 * pow(shine, 2.2) * sunny;
  colour = mix(colour, near_tone, near.x);
  colour = mix(colour, tone(4), ray * 0.07 * sunny);

  /* Plankton: dust in the light by day, sparks of its own light at night. */
  for (var i = 0; i < 3; i++) {
    let n = f32(i);
    let scale = 5.0 + 3.6 * n;
    let g = (p - vec2f(current(p.y, 2.0, 0.6) + t * 0.004, t * (0.003 + 0.002 * n))) * scale + n * 19.0;
    let c = floor(g);
    let r = hash22(c);
    let s = hash22(c + 55.0);
    let at = 0.5 + 0.30 * vec2f(sin(t * 0.23 * (0.4 + r.x) + r.y * 6.3), cos(t * 0.19 * (0.4 + r.y) + r.x * 6.3));
    let away = length(g - c - at) / scale;
    let pulse = pow(0.5 + 0.5 * sin(t * (0.25 + 0.35 * s.x) + s.y * 40.0), 3.0);
    let size = 0.0021 + 0.0020 * s.y;
    let speck = exp(-away * away / (size * size)) * step(0.45, r.x);
    colour += tone(4) * speck * 0.26 * (0.2 + ray) * sunny;
    colour += tone(5) * night() * pulse * step(0.30, s.x) * (speck * 1.25 + 0.13 * exp(-away * 46.0 / (1.0 + s.y)) * pow(smoothstep(0.20, 0.0, away * scale), 1.5));
  }
  return colour;
}
