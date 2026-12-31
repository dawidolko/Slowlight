/*
Raked: a dry garden seen from above, with lines combed around a few stones.
The gravel, the stones and their shadows are baked, so the low sun draws every
ridge of the rake. Only a few leaves come down, each with its own shadow.
Colours: 0 gravel in light, 1 gravel in shade, 2 stone, 3 moss, 4 leaf, 5 light of a stone lantern.
---
title = "Raked"
summary = "A dry garden of combed gravel and stones, where the low sun draws every line."
bake = true
fps = 20

[[palette]]
id = "white-gravel"
title = "White Gravel"
day = ["#f6f2ea", "#c9c4bc", "#7b7d7e", "#7d9a55", "#d5532f", "#ffe2a4"]
dusk = ["#ffcf9f", "#8d6f7e", "#5f5560", "#5f6e48", "#d0432c", "#ffbe6a"]
night = ["#4b5876", "#1b2338", "#20283a", "#1c2c2c", "#7a3038", "#ffb052"]

[[palette]]
id = "river-sand"
title = "River Sand"
day = ["#f0dcbc", "#c29f7c", "#6d5d52", "#8a9450", "#b8372b", "#ffe4a8"]
dusk = ["#ffb27a", "#8c4f4e", "#4c3a40", "#666440", "#b2302a", "#ffc070"]
night = ["#54465c", "#1f1728", "#221a28", "#22281f", "#702c34", "#ffa850"]

[[palette]]
id = "blue-slate"
title = "Blue Slate"
day = ["#dfe7ec", "#9fb0bd", "#4d5b68", "#5f9a86", "#f0a83c", "#fff0c4"]
dusk = ["#d9b7ae", "#5f6484", "#3a4058", "#43705f", "#f09a3a", "#ffd08a"]
night = ["#36506a", "#0f1c2c", "#13202e", "#12302f", "#8a6030", "#ffc878"]
*/

const STONES: i32 = 6;

fn stone(i: i32) -> vec4f {
  let all = array<vec4f, 6>(
    vec4f(-0.52, 0.20, 0.215, 0.150), vec4f(-0.33, 0.055, 0.115, 0.085), vec4f(-0.60, -0.03, 0.075, 0.055),
    vec4f(0.46, -0.38, 0.165, 0.190), vec4f(0.60, -0.26, 0.085, 0.070), vec4f(0.30, 0.66, 0.120, 0.080));
  let s = all[i];
  return vec4f(s.x * aspect() * 0.98, s.y, s.z, s.w);
}

/* How far from the edge of a stone: a dented oval. */
fn edge(p: vec2f, i: i32) -> f32 {
  let s = stone(i);
  let q = turn(f32(i) * 0.9 - 0.4) * (p - s.xy) / s.zw;
  let a = atan2(q.y, q.x);
  let n = f32(i);
  let r = 1.0 + 0.09 * sin(a * 2.0 + n * 2.0) + 0.06 * sin(a * 3.0 + n * 5.0) + 0.03 * sin(a * 5.0 + n);
  return (length(q) - r) * min(s.z, s.w);
}

fn high(p: vec2f) -> f32 {
  var top = 0.0;
  for (var i = 0; i < STONES; i++) {
    let s = stone(i);
    let d = -edge(p, i) / min(s.z, s.w);
    if (d > 0.0) { top = max(top, min(s.z, s.w) * 0.95 * sqrt(saturate1(1.0 - (1.0 - d) * (1.0 - d)))); }
  }
  return top;
}

/* Which line of the rake a place belongs to: rings near a group of stones, long lines elsewhere. */
fn comb(p: vec2f) -> f32 {
  var near = 9.0;
  for (var i = 0; i < STONES; i++) {
    let d = edge(p, i);
    let k = 0.055;
    let h = saturate1(0.5 + 0.5 * (near - d) / k);
    near = mix(near, d, h) - k * h * (1.0 - h);
  }
  let gap = 0.036;
  let rings = 0.036 * 5.5;
  let line = p.y + 0.030 * sin(p.x * 1.15 + 0.6);
  return select(line / gap, near / gap, near < rings);
}

fn rake(p: vec2f) -> f32 {
  let f = fract(comb(p));
  let u = abs(f - 0.5) * 2.0;
  return 0.0105 * (1.0 - u * u * u);
}

fn sun_way() -> vec2f { return normalize(vec2f(sun_x() * 1.1 + 0.05, 0.62)); }

/* x: gravel, y: light on it, z: 0 gravel, 1 stone, 2 moss, w: shadow. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let way = sun_way();
  let climb = mix(0.34, 1.55, saturate1(abs(sun_y())));
  let light = normalize(vec3f(way, climb));
  let e = 0.0022;
  let here = high(p);
  var shadow = 0.0;
  for (var i = 1; i <= 22; i++) {
    let s = f32(i) * 0.017;
    shadow = max(shadow, smoothstep(0.0, 0.022, high(p + way * s) - here - s * climb));
  }
  var near = 9.0;
  for (var i = 0; i < STONES; i++) { near = min(near, edge(p, i)); }
  if (here > 0.0) {
    let g = vec2f(high(p + vec2f(e, 0.0)) - high(p - vec2f(e, 0.0)), high(p + vec2f(0.0, e)) - high(p - vec2f(0.0, e))) / (2.0 * e);
    let rough = noised(p * 11.0).yz * 0.30 + noised(p * 29.0 + 4.0).yz * 0.20 + noised(p * 70.0).yz * 0.11;
    let n = normalize(vec3f(-g * 0.8 + rough, 1.0));
    let level = saturate1(dot(n, light)) / 0.9;
    let spots = 0.88 + 0.16 * fbm(p * 24.0, 3);
    let green = smoothstep(0.10, 0.34, noise(p * 6.0 + 3.0) + 0.45 * smoothstep(0.045, 0.0, -near) - 0.12);
    return vec4f(spots, level * (1.0 - 0.7 * shadow), 1.0 + green, shadow);
  }
  let moss = 0.026 + 0.018 * noise(p * 9.0) + 0.004 * noise(p * 34.0);
  if (near < moss) {
    let n = normalize(vec3f(noised(p * 60.0).yz * 0.55 + noised(p * 24.0).yz * 0.3, 1.0));
    return vec4f(0.90 + 0.2 * noise(p * 80.0), (0.35 + 0.75 * saturate1(dot(n, light))) * (1.0 - 0.45 * shadow), 2.0, shadow);
  }
  let slope = vec2f(rake(p + vec2f(e, 0.0)) - rake(p - vec2f(e, 0.0)), rake(p + vec2f(0.0, e)) - rake(p - vec2f(0.0, e))) / (2.0 * e);
  let grain = hash22(floor(p / 0.0052) + 900.0);
  let n = normalize(vec3f(-slope * 1.15 + (grain - 0.5) * 0.42, 1.0));
  let flat_ = light.z;
  let level = 0.62 + 1.05 * (dot(n, light) - flat_);
  let close = 1.0 - 0.30 * exp(-(near - moss) * 40.0);
  return vec4f(0.965 + 0.07 * grain.y, saturate1(level) * close, 0.0, shadow);
}

/* A maple leaf with five points. */
fn leaf(q: vec2f) -> f32 {
  let a = atan2(q.x, q.y);
  let r = length(q);
  let five = abs(fract(a / TAU * 5.6 + 0.5) - 0.5) * 2.0;
  let long = mix(1.0, 0.62, smoothstep(0.3, 2.4, abs(a)));
  let shape = long * mix(1.0, 0.44, pow(five, 0.9));
  let stem = max(abs(q.x) - 0.035, abs(q.y + 0.55) - 0.55);
  return min((r - shape) * 0.55, stem);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let b = baked(uv);
  let dark = 1.0 - day();
  var light = b.y * (1.0 - 0.62 * b.w);
  let cloud = smoothstep(0.42, 0.78, soft_fbm(p * 0.6 + vec2f(t * 0.008, -t * 0.004), 2));
  light *= 1.0 - 0.16 * cloud;
  let lamp_at = vec2f(0.80 * aspect(), 0.62);
  let lamp = exp(-dot(p - lamp_at, p - lamp_at) * 1.15) * dark * (0.95 + 0.05 * noise(vec2f(t * 0.8, 3.0)));

  /* Leaves fall one by one: high ones are larger and far from their shadow. */
  var shade = 0.0;
  var cover = 0.0;
  var tint = vec3f(0.0);
  for (var i = 0; i < 4; i++) {
    let n = f32(i);
    let run = t / (46.0 + 7.0 * n) + n * 0.37;
    let id = floor(run);
    let f = run - id;
    let r = hash22(vec2f(id, n + 5.0));
    let fall = saturate1(f / 0.34);
    let lift = 1.0 - fall;
    let gone = smoothstep(0.90, 1.0, f);
    let sway = vec2f(sin(fall * 13.0 + r.x * 6.0), 0.6 * cos(fall * 9.0 + r.y * 6.0)) * 0.11 * lift;
    let land_ = vec2f((r.x * 1.8 - 0.9) * aspect(), r.y * 1.7 - 0.85);
    let at = land_ + sway + vec2f(0.45, 0.55) * lift + vec2f(-0.10, -0.03) * gone * 0.4;
    let size = 0.046 * (1.0 + 0.55 * lift) * (0.85 + 0.3 * r.y);
    let shown = smoothstep(0.0, 0.05, f) * (1.0 - gone);
    let spin = turn(r.x * 6.3 + 5.0 * lift * (r.y - 0.4) + gone);
    let tip = 1.0 - 0.45 * abs(sin(fall * 13.0 + r.x * 6.0)) * lift;
    let away = p - at + sun_way() * 0.34 * lift * mix(1.4, 0.6, abs(sun_y())) + sun_way() * 0.006;
    if (dot(away, away) < size * size * 2.6) {
      let q = spin * away / size * vec2f(1.0 / tip, 1.0);
      let blur = 0.04 + 0.55 * lift;
      shade = max(shade, smoothstep(blur, -blur, leaf(q)) * shown * mix(0.55, 0.30, lift));
    }
    let d = p - at;
    if (dot(d, d) < size * size * 1.6) {
      let q = spin * d / size * vec2f(1.0 / tip, 1.0);
      let e = pixel() / size;
      let c = smoothstep(e, -e, leaf(q)) * shown;
      if (c > cover) {
        cover = c;
        let vein = smoothstep(0.05, 0.0, abs(q.x)) * 0.12;
        tint = mix(tone(4), tone(5), 0.22 * r.y) * (0.86 + 0.24 * q.y * tip + vein);
      }
    }
  }
  light *= 1.0 - shade;
  var colour = mix(tone(1), tone(0), light * 1.18) * b.x;
  let kind = b.z;
  let rock = tone(2) * (0.34 + 1.05 * light) * b.x;
  let green = tone(3) * (0.36 + 0.95 * light);
  colour = mix(colour, mix(rock, green, saturate1(kind - 1.0)), smoothstep(0.35, 0.65, kind));
  colour += tone(5) * lamp * (0.06 + 0.34 * light) * mix(0.5, 1.0, night()) * mix(1.0, 0.34, saturate1(kind));
  let lit = mix(0.75, 1.08, saturate1(light + 0.35)) * mix(1.0, 0.62, night());
  colour = mix(colour, tint * lit + tone(5) * lamp * 0.12, cover);
  return colour;
}
