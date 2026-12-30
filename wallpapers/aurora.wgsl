/*
Aurora: green curtains over a snow ridge and the lake under it.
Each curtain is a wall standing on a wandering line. A pixel finds where its line
of sight meets the wall, how high above the lower edge it is, and how obliquely
it looks through the light, which is what brightens the folds. The mountains are baked.
Colours: 0 high sky, 1 horizon, 2 lower aurora, 3 upper aurora, 4 lit snow, 5 rock and shade.
---
title = "Aurora"
summary = "Folded curtains of light over a snow ridge, mirrored in a still lake."
bake = true
fps = 24

[[palette]]
id = "tromso"
title = "Tromsø"
day = ["#7fa3bf", "#e3e6e2", "#ffffff", "#f3f3f0", "#f7f8f6", "#5d7186"]
dusk = ["#2c3d62", "#d99a86", "#8fd6b0", "#c08bb4", "#e8b9ab", "#33405e"]
night = ["#040a17", "#0d2233", "#4df0a0", "#a14fc0", "#587689", "#081019"]

[[palette]]
id = "solar-storm"
title = "Solar Storm"
day = ["#8596a8", "#ecd9ce", "#fff5ef", "#fbe9e2", "#fbf3ee", "#6a6673"]
dusk = ["#3b2f52", "#e08a6c", "#e59aa0", "#d4506a", "#f0b69f", "#43324c"]
night = ["#0a0713", "#231426", "#ff6f7d", "#c01f4b", "#7d626e", "#0e0812"]

[[palette]]
id = "glacier"
title = "Glacier"
day = ["#6f9db4", "#dcebee", "#ffffff", "#eef8fa", "#f4fbfc", "#456a80"]
dusk = ["#26476a", "#c9b3b8", "#7fd3dc", "#7c9ed8", "#d6d4df", "#2a4560"]
night = ["#030b14", "#0b2836", "#3fe0e0", "#3f7be0", "#5c8393", "#05111b"]
*/

const WATER: f32 = -0.44;

fn ridge_line(q: vec2f) -> f32 {
  var sum = 0.0;
  var amplitude = 0.55;
  var scale = 0.36;
  var carry = 1.0;
  for (var i = 0; i < 6; i++) {
    let n = 1.0 - abs(noise(q * scale + f32(i) * 19.0)) * 1.35;
    let sharp = n * n * (0.55 + 0.45 * n);
    sum += sharp * amplitude * carry;
    carry = saturate1(sharp * 1.25);
    amplitude *= 0.43;
    scale *= 2.07;
  }
  return sum;
}

fn terrain(q: vec2f) -> f32 {
  let valley = smoothstep(2.6, 7.0, q.y);
  let gate = 0.62 + 0.38 * smoothstep(0.0, 4.2, abs(q.x - 0.6));
  return ridge_line(q + 3.0) * 2.15 * valley * gate - 0.10;
}

fn eye(p: vec2f) -> vec3f { return normalize(vec3f(p.x * 0.62, (p.y - WATER) * 0.62, 1.0)); }

fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let mirrored = vec2f(p.x, WATER + abs(p.y - WATER));
  let ray = eye(mirrored);
  let origin = vec3f(0.0, 0.05, 0.0);
  var t = 2.4;
  var step_ = 0.0;
  var hit = false;
  for (var i = 0; i < 150; i++) {
    let q = origin + ray * t;
    let gap = q.y - terrain(q.xz);
    if (gap < 0.0) { hit = true; break; }
    step_ = max(gap * 0.42, 0.005 * t);
    t += step_;
    if (t > 26.0 || q.y > 3.6) { break; }
  }
  if (!hit) { return vec4f(-1.0, 0.0, 0.0, 0.0); }
  var near = t - step_;
  for (var i = 0; i < 6; i++) {
    let middle = 0.5 * (near + t);
    let q = origin + ray * middle;
    if (q.y < terrain(q.xz)) { t = middle; } else { near = middle; }
  }
  let q = origin + ray * t;
  let e = 0.006 * t;
  let normal = normalize(vec3f(
    terrain(q.xz - vec2f(e, 0.0)) - terrain(q.xz + vec2f(e, 0.0)),
    2.0 * e,
    terrain(q.xz - vec2f(0.0, e)) - terrain(q.xz + vec2f(0.0, e))));
  let light = normalize(vec3f(select(-1.0, 1.0, sun_x() > 0.0) * (0.35 + abs(sun_x())), 0.35 + 0.5 * abs(sun_y()), -0.35));
  var shade = 1.0;
  var s = 0.08;
  for (var i = 0; i < 14; i++) {
    let r = q + light * s;
    shade = min(shade, 0.5 + 0.5 * (r.y - terrain(r.xz)) / (0.09 * s));
    s *= 1.38;
  }
  let snow = smoothstep(0.42, 0.62, normal.y + 0.10 * noise(q.xz * 3.0)) * smoothstep(-0.05, 0.35, q.y + 0.1 * noise(q.xz * 2.0));
  return vec4f(t, max(dot(normal, light), 0.0) * smoothstep(0.0, 1.0, shade), snow, 0.5 + 0.5 * normal.y);
}

fn wall(x: f32, k: f32, t: f32) -> vec2f {
  let a = noised(vec2f(x * 0.34 + k * 7.0, t * 0.035 + k * 3.0));
  let b = noised(vec2f(x * 1.05 - t * 0.020 + k * 5.0, t * 0.050 + k * 11.0));
  return vec2f(a.x * 1.9 + b.x * 0.75, a.y * 0.34 * 1.9 + b.y * 1.05 * 0.75);
}

fn curtain(ray: vec3f, distance_: f32, k: f32, t: f32) -> vec3f {
  var s = distance_ / ray.z;
  var bend = vec2f(0.0);
  for (var i = 0; i < 4; i++) {
    bend = wall(ray.x * s, k, t);
    s = mix(s, (distance_ + bend.x) / ray.z, 0.72);
  }
  let x = ray.x * s;
  let height = ray.y * s - 0.92;
  let miss = abs(ray.z * s - distance_ - bend.x);
  let thick = 1.0 / max(abs(ray.z - bend.y * ray.x), 0.16);
  let ray_wide = soft(vec2f(x * 3.1 + t * 0.10, t * 0.13 + k * 9.0));
  let ray_fine = soft(vec2f(x * 15.0 - t * 0.22, t * 0.35 + k * 5.0));
  let ray_ = 0.10 + 1.25 * ray_wide * ray_wide * (0.55 + 0.75 * ray_fine);
  let tall = 0.22 + 0.95 * ray_wide * ray_wide * (0.55 + 0.45 * ray_fine);
  let up = max(height, 0.0) / tall;
  let glow = smoothstep(-0.10 - 0.05 * ray_fine, 0.075, height) * (exp(-up * 2.6) + 0.30 * exp(-up * 0.9) * smoothstep(0.2, 1.2, up));
  let part = smoothstep(-0.60, 0.20, noise(vec2f(x * 0.21 + t * 0.013, k * 13.0 + t * 0.017)));
  let hue = mix(tone(2), tone(3), smoothstep(0.30, 1.25, up));
  return hue * glow * ray_ * part * min(thick, 3.2) * exp(-miss * 2.0);
}

fn lights(ray: vec3f) -> vec3f {
  let t = seconds() * 0.75;
  var sum = curtain(ray, 3.6, 1.0, t) * 0.80;
  sum += curtain(ray, 6.4, 2.0, t) * 0.30;
  sum += curtain(ray, 2.3, 3.0, t) * 0.16;
  let spread = noise(vec2f(ray.x * 1.6 + t * 0.02, ray.y * 2.0));
  sum += tone(2) * 0.018 * (1.0 + spread) * exp(-abs(ray.y - 0.34) * 4.0);
  return sum * smoothstep(0.02, 0.16, ray.y);
}

fn heavens(p: vec2f) -> vec3f {
  let ray = eye(p);
  let up = saturate1((p.y - WATER) / 1.44);
  var colour = mix(tone(1), tone(0), pow(up, 0.62));
  let glow = lights(ray);
  let dark = saturate1(night() + dusk() * 0.42);
  colour += glow * dark;
  let cloud = smoothstep(0.48, 0.92, soft_fbm(vec2f(p.x * 0.8 + seconds() * 0.003, p.y * 4.2 + p.x * 0.7), 4));
  colour = mix(colour, tone(2), cloud * 0.42 * day());
  if (night() > 0.0) {
    colour += vec3f(0.75, 0.85, 1.0) * stars(p) * night() * smoothstep(0.1, 0.5, up);
  }
  return colour;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let below = WATER - p.y;
  var look = p;
  var place = uv;
  if (below > 0.0) {
    let depth = 1.0 / (below + 0.03);
    let wave = noise(vec2f(p.x * 2.2 * depth * 0.35, depth * 2.6 + seconds() * 0.12)) + 0.6 * noise(vec2f(p.x * 5.0 * depth * 0.35 + 9.0, depth * 5.3 - seconds() * 0.16));
    let shake = wave * 0.030 * smoothstep(0.0, 0.25, below) + wave * 0.004;
    look = vec2f(p.x + shake * 0.5, WATER + below * 1.02 + shake);
    place = vec2f(uv.x + shake * 0.2, 0.5 - 0.5 * (WATER - max(below + shake, 0.001)));
  }
  let layer = baked(place);
  var colour = heavens(look);
  if (layer.x > 0.0) {
    let overhead = tone(2) * saturate1(night() + dusk() * 0.3) * 0.16 * (0.6 + 0.4 * noise(vec2f(p.x * 0.6 + seconds() * 0.02, 3.0)));
    let rock = tone(5) * (0.55 + 0.65 * layer.w);
    let cold = mix(tone(5), tone(0), 0.35) * (0.8 + 0.6 * layer.w);
    let snow = mix(cold, tone(4), saturate1(layer.y * 1.25));
    var land = mix(rock * (0.75 + 0.6 * layer.y), snow, layer.z);
    land += overhead * (0.25 + layer.z) * layer.w;
    let haze = 1.0 - exp(-pow(max(layer.x - 3.0, 0.0) * 0.058, 1.5));
    colour = mix(land, tone(1), haze * 0.72);
  }
  let mist = exp(-abs(p.y - WATER) * 17.0) * (0.35 + 0.35 * soft(vec2f(p.x * 1.6 + seconds() * 0.015, 2.0)));
  colour = mix(colour, tone(1), mist * 0.55);
  if (below > 0.0) {
    let fade = smoothstep(0.0, 0.7, below);
    colour = mix(colour * 0.82, tone(0) * 0.7, 0.16 + fade * 0.34);
  }
  return colour;
}
