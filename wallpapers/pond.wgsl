/*
Pond: lily pads seen from above, with carp passing under them.
Pads stand on a jittered grid and lean with the water. The flowers open in the
morning and close for the night, rings spread where something touched the surface.
Colours: 0 deep water, 1 sky in the water, 2 pad, 3 pad in shade, 4 flower, 5 carp and moonlight.
---
title = "Pond"
summary = "Lily pads and carp from above; the flowers close for the night."
fps = 24

[[palette]]
id = "june-garden"
title = "June Garden"
day = ["#1d4a4a", "#a9cfc9", "#7fae5b", "#2f6240", "#fff3f2", "#f07a3c"]
dusk = ["#23304a", "#e2a08e", "#5f7f55", "#26443f", "#f7b9c4", "#ef7f4a"]
night = ["#040d15", "#1c3a52", "#1b3a35", "#0a1c1e", "#8fa8c8", "#a9c4d8"]

[[palette]]
id = "lotus"
title = "Lotus"
day = ["#25564f", "#c8dcc4", "#93b86a", "#3b6e47", "#f28bb0", "#fbe9d8"]
dusk = ["#3a2744", "#f0a27c", "#6c7a58", "#33443f", "#e86a98", "#f6d9c4"]
night = ["#0a0713", "#33284e", "#23363a", "#0f1a20", "#9a6fa8", "#c9c0e0"]

[[palette]]
id = "october"
title = "October"
day = ["#2f4038", "#c9cdb8", "#c08a3e", "#6f5a2e", "#fff0c8", "#d9e0dc"]
dusk = ["#2b2230", "#e8a06a", "#a8653a", "#4e3630", "#ffd49a", "#d8c6bc"]
night = ["#08090d", "#2a3038", "#3a3026", "#191614", "#a89a84", "#b8c4cc"]
*/

const GRID: f32 = 0.35;

fn wave(p: vec2f) -> vec2f {
  let t = seconds();
  return 0.012 * vec2f(sin(p.y * 2.1 + t * 0.31) + sin(p.y * 1.1 - t * 0.17), sin(p.x * 1.7 - t * 0.27) + sin(p.x * 0.9 + t * 0.21));
}

/* Rings: a drop falls into one cell of a wide grid now and then. */
fn rings(p: vec2f) -> f32 {
  var sum = 0.0;
  for (var i = 0; i < 3; i++) {
    let beat = seconds() / 9.0 + f32(i) * 0.333;
    let turn_ = floor(beat);
    let age = beat - turn_;
    let r = hash22(vec2f(turn_, 60.0 + f32(i)));
    let d = distance(p, vec2f((r.x * 2.0 - 1.0) * aspect(), r.y * 2.0 - 1.0));
    let front = age * 0.75;
    let gap = d - front;
    sum += sin(gap * 62.0) * exp(-gap * gap * 190.0) * (1.0 - age) * (1.0 - age) * smoothstep(0.0, 0.05, age);
  }
  return sum;
}

/* A carp from above: x how much of it is here, y how bright its back is. */
fn carp(p: vec2f, i: f32) -> vec2f {
  let t = seconds();
  let r = hash22(vec2f(i, 21.0));
  let pace = (0.030 + 0.016 * r.x) * select(-1.0, 1.0, r.y > 0.5);
  let a = t * pace + i * 2.1;
  let wide = vec2f(aspect() * (0.55 + 0.35 * r.y), 0.45 + 0.35 * r.x);
  let at = vec2f(wide.x * sin(a), wide.y * sin(a * 1.6 + i));
  let go = normalize(vec2f(wide.x * cos(a), wide.y * 1.6 * cos(a * 1.6 + i)) * sign(pace));
  let d = p - at;
  let size = 0.150 + 0.050 * r.x;
  if (dot(d, d) > size * size * 2.2) { return vec2f(0.0); }
  let s = dot(d, go) / size;
  let beat = sin(t * 1.5 + i * 1.9 + s * 2.6) * 0.10 * smoothstep(0.7, -1.2, s);
  let c = (d.x * -go.y + d.y * go.x) / size - beat;
  let e = 1.6 * pixel() / size + 0.012;
  let u = saturate1((1.0 - s) / 1.8);
  let half = 0.50 * sqrt(u) * pow(1.0 - u, 1.15) + 0.026 * smoothstep(0.0, 0.2, u);
  let trunk = smoothstep(e, -e, abs(c) - half) * smoothstep(-0.86, -0.80, s) * smoothstep(1.0 + e, 1.0 - e, s);
  let v = (-0.74 - s) / 0.42;
  let fan = smoothstep(e, -e, abs(c) - 0.02 - 0.17 * v) * smoothstep(0.0, 0.1, v) * smoothstep(1.0, 0.92, v + 0.5 * (0.16 - abs(c)) * step(abs(c), 0.16) * 3.0) * 0.62;
  let f = vec2f(s - 0.36 + 0.5 * (abs(c) - 0.18), abs(c) - 0.25);
  let fin = smoothstep(1.15, 0.85, length(f / vec2f(0.055, 0.115))) * 0.55;
  let patch_ = smoothstep(0.50, 0.56, soft(vec2f(s * 3.1 + i * 5.0, c * 4.5 + i))) * trunk;
  return vec2f(max(trunk, max(fan, fin)), patch_ + 0.35 * smoothstep(0.05, 0.0, abs(c)) * trunk * (1.0 - patch_));
}

struct Pad { cover: f32, shade: f32, rim: f32, vein: f32, shadow: f32, flower: f32, petal: f32, heart: f32 }

fn centre_of(c: vec2f) -> vec2f { return (c + 0.5) * GRID; }

fn pads(p: vec2f) -> Pad {
  var out = Pad(0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
  var top = -1.0;
  let base = floor(p / GRID);
  let open = smoothstep(0.0, 0.5, day()) * 0.75 + 0.25 * (1.0 - night());
  for (var y = -1; y <= 1; y++) {
    for (var x = -1; x <= 1; x++) {
      let c = base + vec2f(f32(x), f32(y));
      let r = hash22(c + 11.0);
      let s = hash22(c + 211.0);
      let out_ = length(centre_of(c) / vec2f(aspect(), 1.0));
      let crowd = soft(c * 0.40 + 5.0) + 0.26 * (out_ - 0.62);
      if (crowd < 0.455) { continue; }
      let centre = (c + 0.5 + 0.62 * (r - 0.5)) * GRID;
      let radius = GRID * (0.27 + 0.29 * s.x) * smoothstep(0.38, 0.52, crowd);
      let lean = wave(centre) * 1.6;
      let d = p - centre - lean;
      let away = length(d);
      let a = atan2(d.y, d.x);
      let face = s.y * TAU + 0.05 * sin(seconds() * 0.13 + s.x * 20.0);
      let turn_ = abs(fract((a - face) / TAU + 0.5) - 0.5) * TAU;
      let edge = radius * (1.0 + 0.022 * sin(a * 7.0 + s.x * 30.0) + 0.012 * sin(a * 17.0));
      let notch = away * turn_ * 0.9 - 0.02 * radius - 0.10 * away * away / radius;
      let inside = min(edge - away, notch);
      let soft_shade = d + vec2f(sun_x() * 0.028, 0.030);
      out.shadow = max(out.shadow, 0.75 * smoothstep(0.045, -0.035, length(soft_shade) - radius));
      let cover = smoothstep(-pixel(), pixel(), inside);
      if (cover > 0.0 && r.x + s.y > top) {
        top = r.x + s.y;
        let veins = 11.0 + floor(5.0 * r.y);
        let line = abs(fract((a - face) / TAU * veins) - 0.5) / veins * TAU * away;
        out.cover = max(cover, out.cover * (1.0 - cover));
        out.vein = smoothstep(0.0042, 0.0008, abs(line - 0.5 / veins * TAU * away)) * smoothstep(1.0, 0.45, away / radius);
        out.rim = smoothstep(0.020, 0.0, inside);
        out.shade = saturate1(0.42 + 0.40 * s.x + 0.30 * dot(d, vec2f(sun_x(), 0.8)) / radius + 0.10 * noise(d * 34.0 + c * 9.0));
        out.flower = 0.0;
      }
      if (r.y > 0.66 && s.x > 0.15) {
        let at = centre + lean + radius * 0.42 * vec2f(cos(face + 2.6), sin(face + 2.6));
        let f = p - at;
        let size = GRID * (0.20 + 0.07 * r.x) * mix(0.52, 1.0, open);
        let l = length(f) / size;
        if (l < 1.25) {
          let fa = atan2(f.y, f.x) + r.x * 9.0;
          var petal = 0.0;
          var tint = 0.0;
          for (var k = 0; k < 3; k++) {
            let n = f32(k);
            let count = 9.0 - n;
            let w = abs(fract(fa / TAU * count + n * 0.5) - 0.5) * 2.0;
            let reach = (1.0 - 0.27 * n) * (1.0 - 0.55 * w * w * w);
            let on = smoothstep(0.04, -0.04, l - reach);
            petal = max(petal, on);
            tint = mix(tint, 0.42 + 0.22 * n + 0.30 * l / reach - 0.34 * w * w, on);
          }
          out.flower = max(out.flower, petal);
          out.petal = tint;
          out.heart = smoothstep(0.24, 0.17, l) * open;
          if (petal > 0.5) { top = 9.0; }
        }
      }
    }
  }
  return out;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let ring = rings(p);
  let stir = noised(p * 1.7 + vec2f(t * 0.035, -t * 0.024)).yz * 0.010 + noised(p * 5.5 - vec2f(t * 0.09, t * 0.06)).yz * 0.0016;
  let q = p + stir + ring * 0.006;

  /* The bottom, then the carp, then the sky on the surface. */
  let depth = 0.5 + 0.5 * noise(q * 1.1 + 4.0);
  var colour = tone(0) * (0.62 + 0.75 * depth) + tone(3) * 0.12 * soft_fbm(q * 5.0, 3);
  for (var i = 0; i < 5; i++) {
    let dark = carp(q + vec2f(0.03 * sun_x(), 0.05), f32(i));
    colour *= 1.0 - 0.38 * dark.x;
  }
  for (var i = 0; i < 5; i++) {
    let fish = carp(q, f32(i));
    let pale = mix(vec3f(0.86, 0.82, 0.74), tone(5), 0.10);
    let skin = mix(pale, tone(5), fish.y) * mix(1.0, 0.30, night());
    colour = mix(colour, mix(skin, tone(0), 0.24), fish.x * 0.92);
  }
  let pad = pads(p);
  colour *= 1.0 - 0.55 * pad.shadow * (1.0 - 0.5 * night());
  let cloud = smoothstep(0.38, 0.92, soft_fbm(q * vec2f(0.62, 0.9) + vec2f(t * 0.008, 2.0) + stir * 5.0, 4));
  colour = mix(colour, tone(1), (0.10 + 0.34 * cloud) * (1.0 - 0.45 * pad.shadow));
  colour += tone(1) * 0.45 * max(ring, 0.0) + tone(1) * 0.10 * smoothstep(0.012, 0.020, length(stir)) * day();
  if (night() > 0.0) {
    let moon = vec2f(sun_x() * aspect() * 0.6, 0.35) + stir * 1.5;
    let d = distance(p, moon);
    colour += tone(5) * night() * (0.80 * smoothstep(0.100, 0.088, d) + 0.16 * exp(-d * 4.5));
  }

  var leaf = mix(tone(3), tone(2), pad.shade);
  leaf = mix(leaf, mix(tone(2), tone(1), 0.45), pad.vein * 0.35 + pad.rim * 0.30);
  leaf *= 1.0 - 0.16 * smoothstep(0.35, 0.75, soft(p * 7.0));
  colour = mix(colour, leaf, pad.cover);
  let bloom = mix(tone(4) * 0.55, mix(tone(4), vec3f(luma(tone(4)) * 1.25), 0.35), saturate1(pad.petal));
  colour = mix(colour, bloom, pad.flower);
  return mix(colour, vec3f(0.93, 0.60, 0.08) * mix(1.0, 0.25, night()), pad.heart);
}
