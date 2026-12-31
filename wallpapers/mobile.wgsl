/*
Mobile: cut shapes on thin wires, turning in still air before a wall.
Five rods hang one under another. Each turns at its own pace, so it looks longer
and shorter, and the shapes at its ends come forward and go back. Their shadows
lie on the wall where the sun of this hour puts them.
Colours: 0 wall in light, 1 wall in shade, 2 first shape, 3 second shape, 4 third shape, 5 wire and lamp.
---
title = "Mobile"
summary = "Coloured shapes on wires, turning slowly before a sunlit wall."
fps = 24

[[palette]]
id = "studio"
title = "Studio"
day = ["#f4efe6", "#d9d0c4", "#d9402f", "#1f3a5f", "#eab13a", "#2a2624"]
dusk = ["#f0b58c", "#8e5a62", "#c4302c", "#2a2c52", "#f0a23a", "#2a1a20"]
night = ["#2c3044", "#10121c", "#a83a34", "#3a5282", "#c8923a", "#8a8fa6"]

[[palette]]
id = "sorbet"
title = "Sorbet"
day = ["#fdeee9", "#ecc9c6", "#f2745f", "#4fa3a0", "#f6c667", "#5a4650"]
dusk = ["#f7a99b", "#9a5a80", "#e85a5e", "#3f7f92", "#fbbf6a", "#43263f"]
night = ["#34243f", "#150e1e", "#b54c5c", "#3a8088", "#c99a50", "#a08cae"]

[[palette]]
id = "monochrome"
title = "Monochrome"
day = ["#f1f1ef", "#cfcfcc", "#1c1c1e", "#77787c", "#c23b2e", "#1c1c1e"]
dusk = ["#d8c4b8", "#7c6d72", "#1e1a20", "#6a666e", "#c43c2e", "#1c181e"]
night = ["#26282c", "#0d0e10", "#c9cacc", "#5c5f66", "#a8382e", "#85888f"]

[[palette]]
id = "grove"
title = "Grove"
day = ["#edf1e4", "#c5cfb8", "#2f6b4f", "#c9702f", "#dcb64a", "#2c3328"]
dusk = ["#e3b58a", "#6f6a5e", "#2f5a4a", "#c05a2c", "#e0a840", "#23261f"]
night = ["#1f2c2a", "#0a1110", "#3f8468", "#a8602e", "#b8963e", "#8ba39a"]
*/

const RODS: i32 = 5;
const SCALE: f32 = 1.36;

struct Rod { at: vec2f, left: vec2f, right: vec2f, deep: f32 }

fn length_of(i: i32) -> vec2f {
  let sizes = array<vec2f, 5>(vec2f(0.62, 0.40), vec2f(0.26, 0.60), vec2f(0.46, 0.24), vec2f(0.20, 0.40), vec2f(0.24, 0.30));
  return sizes[i];
}

/* A leaf cut from sheet metal, seen from the side while it turns. */
fn leaf(p: vec2f, size: f32, spin: f32, kind: f32) -> f32 {
  let flat_ = max(abs(cos(spin)), 0.10);
  let q = vec2f(p.x / flat_, p.y + size * 0.92) / size;
  let a = atan2(q.x, q.y);
  let r = 0.80 + 0.17 * cos(a + kind * 1.9) + 0.13 * cos(2.0 * a + kind * 2.7) + 0.07 * cos(3.0 * a - kind * 4.1);
  return (length(q) - r) * size * mix(flat_, 1.0, 0.35);
}

fn string_(p: vec2f, a: vec2f, b: vec2f) -> f32 {
  return length(vec2f(p.x - a.x, p.y - clamp(p.y, b.y, a.y)));
}

fn bow(p: vec2f, a: vec2f, b: vec2f, rise: f32) -> f32 {
  let h = saturate1((p.x - a.x) / (b.x - a.x));
  let u = h * 2.0 - 1.0;
  return length(p - mix(a, b, h) - vec2f(0.0, rise * (1.0 - u * u)));
}

struct Seen { cover: f32, colour: vec3f }

/* The whole mobile. With soft at zero it is the thing itself, otherwise its shadow. */
fn mobile(p: vec2f, blur: f32) -> Seen {
  let t = seconds();
  let e = pixel() / SCALE + blur;
  let width = 0.0022 + 0.25 * pixel();
  let faint = select(1.0, 0.55, blur > 0.0);
  var at = vec2f(-0.05 * aspect(), 0.56);
  var cover = smoothstep(width + e, width - min(e, width), string_(p, vec2f(at.x, 1.3), at)) * faint;
  var colour = tone(5);
  var deep = 0.0;
  for (var i = 0; i < RODS; i++) {
    let n = f32(i);
    let l = length_of(i);
    let turn_ = t * (0.062 + 0.021 * n) * select(1.0, -1.0, i % 2 == 1) + n * 1.9 + 0.35 * sin(t * 0.05 + n * 2.0);
    let c = cos(turn_) * 0.92 + 0.08 * sign(cos(turn_));
    let tip = 0.030 * sin(t * 0.16 + n * 1.7) + 0.02;
    /* The bow of a rod passes through the point where it hangs. */
    let rise = 0.05 * (l.x + l.y) * abs(c);
    let u = (l.x - l.y) / (l.x + l.y);
    let low = at - vec2f(0.0, rise * (1.0 - u * u));
    let a = low + vec2f(-l.x * c, tip * l.x * 2.0);
    let b = low + vec2f(l.y * c, -tip * l.y * 2.0);
    let rod = bow(p, a, b, rise);
    let thin = smoothstep(width * 1.35 + e, width * 1.35 - min(e, width), rod) * faint;
    if (thin > 0.0) { colour = mix(colour, tone(5), thin); cover = max(cover, thin); }
    let next = i % 2 == 0;
    let drop = 0.10;
    let child = select(a, b, next);
    let own = select(b, a, next);
    let z = sin(turn_) * select(1.0, -1.0, next);
    for (var m = 0; m < 2; m++) {
      if (m == 1 && i < RODS - 1) { break; }
      let hang = select(own, child, m == 1);
      let near = select(z * select(l.y, l.x, next), -z * select(l.x, l.y, next), m == 1);
      let size = (0.125 + 0.030 * sin(n * 2.6 + 1.0) - 0.030 * f32(m)) * (1.0 + 0.28 * near);
      let from_ = hang - vec2f(0.0, 0.045);
      if (abs(p.x - hang.x) > size * 1.5 + blur * 2.0 || abs(p.y - hang.y + size) > size * 1.6 + blur * 2.0) { continue; }
      let string = smoothstep(width * 0.8 + e, width * 0.8 - min(e, width * 0.8), string_(p, hang, from_)) * faint;
      if (string > 0.0) { colour = mix(colour, tone(5), string); cover = max(cover, string); }
      let spin = turn_ * 1.0 + t * 0.045 * (1.0 + n * 0.3) + n + f32(m) * 2.0;
      let d = leaf(p - from_, size, spin, n + 0.7 * f32(m));
      let face = smoothstep(e, -e, d);
      if (face > 0.0) {
        let pick = (i + m * 2) % 3;
        var metal = tone(2);
        if (pick == 1) { metal = tone(4); }
        if (pick == 2) { metal = tone(3); }
        let facing = cos(spin) * sign(sun_x() + 0.001) * 0.5 + 0.5 * abs(sin(spin));
        let bright = 0.80 + 0.26 * facing + 0.10 * (p.y - from_.y + size) / size;
        let rim = smoothstep(0.010, 0.0, -d) * 0.16;
        colour = mix(colour, metal * bright + rim * metal, face);
        cover = max(cover, face);
      }
    }
    if (i < RODS - 1) {
      let below = child - vec2f(0.0, drop + 0.11 * step(0.5, fract(n * 0.5 + 0.5)));
      let string = smoothstep(width * 0.8 + e, width * 0.8 - min(e, width * 0.8), string_(p, child, below)) * faint;
      if (string > 0.0) { colour = mix(colour, tone(5), string); cover = max(cover, string); }
      at = below;
    }
  }
  return Seen(cover, colour);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let from_sun = vec2f(-sun_x() * 0.40, -0.10 - 0.24 * abs(sun_y()));
  let place = vec2f(sun_x() * aspect() * 0.75, 0.35 + 0.65 * abs(sun_y()));
  let reach = distance(p * vec2f(0.75, 1.0), place * vec2f(0.75, 1.0));
  let lit = exp(-reach * reach * mix(0.30, 0.62, 1.0 - day()));
  var wall = mix(tone(1), tone(0), 0.12 + 0.88 * lit);
  /* The wash of the brush on the wall. */
  wall *= 1.0 + 0.020 * noise(vec2f(p.x * 2.2 + 0.4 * p.y, p.y * 7.0)) + 0.014 * noise(p * vec2f(11.0, 37.0));
  let cloud = soft(vec2f(p.x * 0.4 - t * 0.012, p.y * 0.4 + t * 0.006));
  wall *= 1.0 - 0.07 * cloud;
  let q = p / SCALE;
  let shadow = mobile(q - from_sun, 0.016).cover;
  let second = mobile(q - from_sun * 1.18, 0.040).cover;
  wall = mix(wall, tone(1) * mix(0.62, 0.42, night()), 0.46 * shadow + 0.20 * second);
  let thing = mobile(q, 0.0);
  return mix(wall, thing.colour, thing.cover);
}
