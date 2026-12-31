/*
Balloons: a morning start over soft hills.
Each balloon is one round shape with sewn panels that turns a little as it drifts.
After dark the burners light the envelopes from inside, one after another.
Colours: 0 high sky, 1 low sky, 2 far hills, 3 near fields, 4 first cloth, 5 second cloth.
---
title = "Balloons"
summary = "Hot-air balloons drifting over hills, lit from inside after dark."
bake = true
fps = 24

[[palette]]
id = "festival"
title = "Festival"
day = ["#6fa6d6", "#f6ead2", "#8fb0b4", "#5f8050", "#e4483a", "#f7c548"]
dusk = ["#4b4f92", "#ffb487", "#8a6a8e", "#3d3a48", "#d8423f", "#ffb440"]
night = ["#060a20", "#28305c", "#171c3c", "#070a16", "#e2473a", "#ffb03a"]

[[palette]]
id = "linen"
title = "Linen"
day = ["#a9c3cf", "#fbf1e2", "#b9b9a4", "#8c8a62", "#c96f4a", "#fbf3e0"]
dusk = ["#6a5c86", "#ffc79c", "#a07a80", "#4d3f44", "#c4604a", "#ffe3bd"]
night = ["#0b0c1c", "#35304e", "#1d1a30", "#0a0910", "#c86446", "#ffdba6"]

[[palette]]
id = "lagoon"
title = "Lagoon"
day = ["#5fb3bf", "#eef6e0", "#7fb7a4", "#2f7a64", "#0f6f86", "#ffd66b"]
dusk = ["#235a74", "#f5c98c", "#4f7f86", "#173f42", "#11718a", "#ffc65a"]
night = ["#02101a", "#123c4c", "#0a2630", "#030f12", "#1687a0", "#ffc04a"]
*/

const MANY: i32 = 9;

fn ridge(x: f32, i: f32) -> f32 {
  let s = 0.55 + 0.35 * i;
  return -0.26 - 0.150 * i + (0.24 - 0.022 * i) * noise(vec2f(x * s + i * 13.0, i * 5.0)) + 0.045 * noise(vec2f(x * s * 3.3, i * 9.0 + 2.0));
}

/* The land: x how near it is, y cover, z what grows there, w the hollow under the next hill. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  var out = vec4f(0.0);
  for (var k = 0; k < 5; k++) {
    let i = f32(k);
    let top = ridge(p.x, i);
    let trees = 0.010 * (0.5 + 0.75 * i) * (0.35 + abs(noise(vec2f(p.x * (60.0 - 9.0 * i), i * 3.0)))) * smoothstep(0.0, 0.18, noise(vec2f(p.x * 2.0, i + 40.0)));
    let c = smoothstep(-pixel(), pixel(), top + trees - p.y);
    if (c <= 0.0) { continue; }
    let depth = max(top - p.y, 0.0);
    let q = vec2f(p.x * (1.8 + 0.4 * i) + depth * 4.0 * noise(vec2f(p.x, i)), depth * (16.0 - 1.5 * i));
    let field = hash21(floor(q + 0.6 * vec2f(noise(q * 0.6), noise(q * 0.6 + 7.0))) + i * 20.0);
    let hedge = soft_fbm(p * vec2f(70.0, 130.0) / (1.0 + 0.3 * i), 3);
    let slope = noised(vec2f(p.x * (0.55 + 0.35 * i) + i * 13.0, i * 5.0)).y;
    let edge = smoothstep(0.0, 0.004 + 0.002 * i, trees - max(top + trees - p.y, 0.0) * 0.6);
    let grow = (0.60 * field + 0.35 * hedge + 0.45 * slope * sign(sun_x() + 0.001) + 0.08) * (1.0 - 0.72 * edge);
    out = mix(out, vec4f((i + 1.0) / 5.0, 1.0, grow, exp(-depth * 9.0)), c);
  }
  return out;
}

fn disc_at() -> vec2f { return vec2f(sun_x() * aspect() * 0.62, -0.12 + 0.86 * abs(sun_y())); }

fn sky(p: vec2f) -> vec3f {
  var c = mix(tone(1), tone(0), smoothstep(-0.45, 1.05, p.y));
  let d = distance(p, disc_at());
  let lamp = mix(vec3f(1.0, 0.97, 0.88), vec3f(0.84, 0.89, 1.0), night());
  c = mix(c, lamp, 0.40 * exp(-d * 2.6) * mix(1.0, 0.4, night()));
  c = mix(c, lamp, smoothstep(0.052 + pixel(), 0.052 - pixel(), d));
  let wisp = soft_fbm(vec2f(p.x * 1.1 - seconds() * 0.004, p.y * 4.2 + 3.0), 4);
  return mix(c, mix(tone(1), vec3f(1.0), 0.35 * day()), 0.55 * smoothstep(0.50, 0.82, wisp) * smoothstep(-0.3, 0.2, p.y) * mix(1.0, 0.25, night()));
}

fn half_at(y: f32) -> f32 {
  if (y > -0.18) { return sqrt(max(1.0 - y * y, 0.0)); }
  let t = saturate1((y + 1.36) / 1.18);
  return mix(0.19, 0.984, sin(t * 1.5708) * (0.86 + 0.14 * t));
}

/* One balloon in its own space, where the envelope has the radius 1. */
fn balloon(q: vec2f, e: f32, seed: vec2f, n: i32, lit: f32) -> vec4f {
  var colour = vec3f(0.0);
  var cover = 0.0;
  if (q.y < -1.30) {
    let rope = abs(abs(q.x) - mix(0.105, 0.17, saturate1((q.y + 1.86) / 0.5)));
    let r = smoothstep(0.012 + e, 0.0, rope) * step(-1.86, q.y) * 0.75;
    let basket = smoothstep(e, -e, max(abs(q.x) - 0.135 + 0.10 * (-1.84 - q.y), abs(q.y + 1.95) - 0.115));
    let wicker = 0.75 + 0.25 * step(0.5, fract(q.y * 26.0)) * step(0.0, e * -1.0 + 0.03);
    colour = mix(tone(3) * 0.55, vec3f(0.34, 0.20, 0.10) * mix(1.0, 0.16, night()) * wicker + tone(5) * 0.10 * lit, basket);
    cover = max(r, basket);
  }
  let half = half_at(q.y);
  let c = smoothstep(e, -e, abs(q.x) - half) * smoothstep(-1.36 - e, -1.36 + e, q.y) * smoothstep(1.0 + e, 1.0 - e, q.y);
  if (c > 0.0) {
    let across = clamp(q.x / max(half, 0.02), -0.999, 0.999);
    let lon = asin(across) + seed.x * TAU + 0.35 * sin(seconds() * 0.021 + seed.y * TAU);
    let gores = 16.0;
    let g = lon * gores / TAU;
    let k = floor(g);
    let odd = abs(k - 2.0 * floor(k * 0.5));
    var pick = odd;
    let kind = n % 4;
    if (kind == 1) { pick = step(0.5, fract(q.y * 1.9 + 0.5 * abs(fract(g * 0.5) * 2.0 - 1.0) + 0.2)); }
    if (kind == 2) { pick = smoothstep(-e, e, abs(q.y - 0.12) - 0.30) * (1.0 - odd * step(0.62, q.y)); }
    if (kind == 3) { pick = step(0.5, fract(k * 0.25 + 0.01)); }
    let cloth = mix(tone(4), tone(5), pick);
    let wide = max(sqrt(1.0 - across * across), 0.12);
    let seam = smoothstep(0.09, 0.0, (0.5 - abs(fract(g) - 0.5)) * wide);
    let puff = 0.5 + 0.5 * cos((fract(g) - 0.5) * TAU * 0.5);
    let normal = normalize(vec3f(across, q.y * 0.9, sqrt(max(1.0 - across * across, 0.0)) * 0.9 + 0.05));
    let beam = normalize(vec3f(sun_x() * 0.9, 0.25 + 0.6 * abs(sun_y()), 0.55));
    let light = 0.42 + 0.68 * max(dot(normal, beam), 0.0) + 0.10 * (puff - 0.5);
    var body = cloth * light * mix(1.0, 0.13, night()) * mix(1.0, 0.86, dusk());
    body = mix(body, tone(0) * light, 0.10);
    let flame = q - vec2f(0.0, -1.15);
    let inner = exp(-dot(flame, flame) * 0.42) * (0.72 + 0.28 * puff);
    body += cloth * tone(5) * inner * lit * 1.75 + cloth * inner * lit * 0.35;
    body *= 1.0 - 0.30 * seam;
    body *= 1.0 - 0.55 * smoothstep(-1.24, -1.34, q.y);
    colour = mix(colour, body, c);
    cover = max(cover, c);
  }
  return vec4f(colour, cover);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  var colour = sky(p);
  if (night() > 0.0) { colour += vec3f(0.9, 0.94, 1.0) * stars(p) * night() * smoothstep(-0.1, 0.6, p.y); }
  let b = baked(uv);
  if (b.y > 0.0) {
    let near = b.x;
    var land = mix(tone(2), tone(3), smoothstep(0.2, 1.0, near)) * (0.42 + 1.05 * b.z);
    land = mix(land, tone(1), 0.55 * (1.0 - near) * (0.5 + 0.5 * b.w));
    let shade = soft_fbm(vec2f(p.x * 0.9 - t * 0.008, p.y * 2.6), 2);
    land *= mix(1.0, 0.78 + 0.40 * shade, day());
    let mist = b.w * (0.30 + 0.70 * soft_fbm(vec2f(p.x * 1.5 - t * 0.010, p.y * 5.0 + t * 0.004), 3)) * (1.0 - 0.55 * near);
    colour = mix(colour, mix(land, tone(1), 0.62 * mist), b.y);
  }
  for (var i = 0; i < MANY; i++) {
    let f = f32(i);
    let r = hash22(vec2f(f, 5.0));
    let s = hash22(vec2f(f, 23.0));
    let near = (f + 0.5) / f32(MANY);
    let size = mix(0.040, 0.255, pow(near, 1.8));
    let wide = aspect() + 1.4 * size + 0.1;
    let lane = fract(f * 0.618 + 0.07 + 0.05 * r.x + 0.03 * sin(t * 0.004 + r.y * TAU) + t * 0.0011);
    let at = vec2f((lane * 2.0 - 1.0) * wide, mix(-0.02, 0.62, fract(f * 0.382 + 0.55 + 0.1 * s.x)) * (1.0 - 0.35 * near) + 0.16 * near + 0.022 * sin(t * 0.045 + r.y * TAU));
    let q = (p - at) / size;
    if (abs(q.x) > 2.6 || q.y > 2.2 || q.y < -2.7) { continue; }
    let burn = smoothstep(0.42, 0.62, soft(vec2f(t * 0.11 + r.x * 50.0, f)));
    let lit = (1.0 - day()) * mix(0.55, 1.0, night()) * (0.30 + 0.70 * burn);
    colour += tone(5) * lit * 0.10 * exp(-dot(q, q) * 0.55) * smoothstep(2.6, 1.6, length(q));
    let one = balloon(q, pixel() / size, s, i, lit);
    colour = mix(colour, mix(one.rgb, tone(1), 0.52 * pow(1.0 - near, 1.4) * mix(1.0, 0.4, night())), one.a);
  }
  return colour;
}
