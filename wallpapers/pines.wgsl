/*
Pines: a forest climbing out of the mist.
Eight ridges of trees are baked as two depths and an edge per pixel. Each frame
only lets the mist move between them, thicker at the foot of every ridge.
Colours: 0 high sky, 1 mist, 2 far trees, 3 near trees, 4 sun or moon, 5 light in the mist.
---
title = "Pines"
summary = "Ridges of dark trees with mist moving between them."
bake = true
fps = 24

[[palette]]
id = "karkonosze"
title = "Karkonosze"
day = ["#a9c3cb", "#eef1ea", "#7f9c98", "#1d3532", "#fffdf0", "#ffffff"]
dusk = ["#59638a", "#f3b595", "#8d6a78", "#231c2c", "#ffdfa8", "#ffcfa0"]
night = ["#060c17", "#22384a", "#1d3442", "#03070b", "#d6e4f0", "#5f7f95"]

[[palette]]
id = "redwood"
title = "Redwood"
day = ["#c5cbbd", "#f4ecdc", "#a68f78", "#3a2019", "#fffaea", "#fffaf0"]
dusk = ["#7a4f5c", "#f2a46f", "#9c5548", "#2a1014", "#ffd892", "#ffbe84"]
night = ["#0c090d", "#3a2c30", "#34232a", "#070405", "#eddccf", "#8f7068"]

[[palette]]
id = "taiga"
title = "Taiga"
day = ["#8fb1c9", "#e6eef4", "#7694ab", "#16283c", "#ffffff", "#ffffff"]
dusk = ["#3c4a78", "#c9a3b8", "#665f88", "#161a30", "#ffdccb", "#f0bccb"]
night = ["#040916", "#182f4e", "#142845", "#02050c", "#cfe2ff", "#4c74a6"]
*/

const RIDGES: i32 = 8;

fn ground(x: f32, k: f32) -> f32 {
  let near = k / f32(RIDGES - 1);
  let wide = mix(1.5, 0.55, near);
  let level = mix(0.34, -1.02, pow(near, 0.85));
  return level + mix(0.17, 0.20, near) * noise(vec2f(x * wide + k * 5.1, k * 3.3)) + 0.05 * noise(vec2f(x * wide * 3.1, k * 9.7));
}

fn trees(p: vec2f, k: f32) -> f32 {
  let near = k / f32(RIDGES - 1);
  let size = mix(0.055, 0.62, pow(near, 1.7));
  var gap = p.y - ground(p.x, k) - size * 0.26 * near;
  for (var i = 0; i < 3; i++) {
    let wide = size * (0.34 + 0.11 * f32(i));
    let g = p.x / wide + f32(i) * 0.37 + k * 3.7;
    let c = floor(g);
    for (var j = -1; j <= 1; j++) {
      let id = c + f32(j);
      let r = hash22(vec2f(id, k * 13.0 + f32(i) * 41.0));
      let s = hash22(vec2f(id, k * 13.0 + f32(i) * 41.0 + 300.0));
      let trunk = (id + 0.2 + 0.6 * r.x - f32(i) * 0.37 - k * 3.7) * wide;
      let tall = size * (0.55 + 0.75 * r.y * r.y);
      let foot = ground(trunk, k) - size * 0.05;
      let v = (p.y - foot) / tall;
      if (v < 0.0 || v > 1.02) { continue; }
      let x = p.x - trunk;
      let side = select(0.0, 1.0, x > 0.0);
      let tiers = 8.0 + 7.0 * s.x;
      let branch = fract(-v * tiers + side * 0.43 + s.y);
      let droop = 0.55 + 0.45 * branch;
      let needles = 0.86 + 0.28 * soft(vec2f(p.y / tall * 74.0, id * 3.0 + side * 9.0));
      let taper = pow(1.0 - v, 0.86) * smoothstep(-0.02, 0.10, v + 0.02);
      let half = tall * (0.145 + 0.05 * s.y) * taper * droop * needles + tall * 0.004;
      gap = min(gap, (abs(x) - half) * 0.8);
    }
  }
  return gap;
}

fn bake(p: vec2f, uv: vec2f) -> vec4f {
  var front = -1.0;
  var behind = -1.0;
  var cover = 0.0;
  for (var i = RIDGES - 1; i >= 0; i--) {
    let c = smoothstep(pixel() * 0.8, -pixel() * 0.8, trees(p, f32(i)));
    if (c <= 0.0) { continue; }
    if (front < 0.0) {
      front = f32(i);
      cover = c;
      if (c >= 1.0) { behind = front; break; }
    } else if (c > 0.5) {
      behind = f32(i);
      break;
    }
  }
  return vec4f(front, behind, cover, 1.0);
}

fn sky(p: vec2f) -> vec3f {
  let up = saturate1((p.y - 0.05) / 0.95);
  var colour = mix(tone(1), tone(0), 1.0 - exp(-up * 1.9));
  let place = vec2f(sun_x() * aspect() * 0.55, 0.20 + abs(sun_y()) * 0.62);
  let d = distance(p, place);
  colour = mix(colour, tone(4), 0.62 * exp(-d * 2.6) * (1.0 - 0.72 * night()));
  let radius = mix(0.075, 0.05, night());
  colour = mix(colour, tone(4), smoothstep(radius + pixel() * 2.0, radius - pixel() * 2.0, d) * 0.92);
  if (night() > 0.0) {
    colour += tone(4) * stars(p) * night() * smoothstep(0.0, 0.3, up);
  }
  return colour;
}

fn ridge_colour(p: vec2f, k: f32) -> vec3f {
  if (k < -0.5) { return sky(p); }
  let near = k / f32(RIDGES - 1);
  let place = vec2f(sun_x() * aspect() * 0.55, 0.20 + abs(sun_y()) * 0.62);
  let warm = exp(-distance(p, place) * 1.5);
  var colour = mix(mix(tone(1), tone(2), 0.55), tone(2), smoothstep(0.0, 0.42, near));
  colour = mix(colour, tone(3), smoothstep(0.25, 1.0, near));
  let t = seconds() * (0.006 + 0.010 * near);
  let drift = vec2f(p.x * mix(1.6, 0.75, near) - t + k * 4.7, p.y * mix(5.2, 2.0, near) + k * 2.3);
  let body = soft_fbm(drift + 0.45 * vec2f(soft(drift * 0.8 + t * 0.7), 0.0), 4);
  let foot = ground(p.x, k);
  let low = smoothstep(mix(0.14, 0.62, near), mix(-0.10, -0.20, near), p.y - foot);
  let mist = saturate1(low * smoothstep(0.22, 0.70, body + low * 0.22) * mix(1.0, 0.92, near));
  let lit = mix(tone(1), tone(5), warm * 0.8);
  return mix(colour, lit, mist * mix(0.92, 0.50, near));
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let layer = baked(uv);
  let front = floor(layer.x + 0.5);
  let behind = floor(layer.y + 0.5);
  var colour = ridge_colour(p, front);
  if (layer.z < 0.999 && front > -0.5) { colour = mix(ridge_colour(p, behind), colour, layer.z); }
  return colour;
}
