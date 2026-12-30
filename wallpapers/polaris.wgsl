/*
Polaris: a sky that turns at the real speed, once in 23 hours 56 minutes.
The stars are invented, their motion is not: the angle comes from the Earth
rotation angle for the current time. By day the same sky is an engraved chart.
Colours: 0 high sky or paper, 1 horizon, 2 Milky Way, 3 warm stars, 4 cool stars or ink, 5 hills.
---
title = "Polaris"
summary = "Stars circling the pole at their real speed, and an engraved chart of them by day."
bake = false
fps = 12

[[palette]]
id = "observatory"
title = "Observatory"
day = ["#f1e9d6", "#e3d6bb", "#cdbd9c", "#a4502f", "#2a3044", "#35394a"]
dusk = ["#24375c", "#d08a6a", "#53648a", "#ffd9a8", "#dfe9ff", "#141826"]
night = ["#050912", "#16283a", "#5d6f94", "#ffd2a0", "#cfe0ff", "#020408"]

[[palette]]
id = "copper-plate"
title = "Copper Plate"
day = ["#e9d3bc", "#dcbb9b", "#c69f7c", "#7d2f1c", "#40221c", "#4c2a22"]
dusk = ["#3d2c45", "#d9775a", "#7a5266", "#ffcf96", "#ffe6d2", "#1c1018"]
night = ["#0b0709", "#33201f", "#8a5f55", "#ffc48a", "#ffe3cf", "#050203"]

[[palette]]
id = "cyanotype"
title = "Cyanotype"
day = ["#1f4f86", "#2a609b", "#4a7fb6", "#ffe9b8", "#f2f7fa", "#163c68"]
dusk = ["#1a3a68", "#7f8fa8", "#4a6fa0", "#ffe0b0", "#e3f0ff", "#0d2140"]
night = ["#040c1a", "#0d2c4a", "#3f74ad", "#ffe2b4", "#cfe8ff", "#02060e"]
*/

const POLE: vec2f = vec2f(0.42, 0.22);

struct Star { place: vec2f, size: f32, warmth: f32 }

fn star_in(c: vec2f, salt: f32) -> Star {
  let a = hash22(c + salt);
  let b = hash22(c + salt + 131.0);
  return Star(c + 0.12 + 0.76 * a, b.x, b.y);
}

fn hills(x: f32) -> f32 {
  return -0.88 + 0.10 * noise(vec2f(x * 0.8, 3.0)) + 0.035 * noise(vec2f(x * 2.7, 8.0));
}

fn pines(p: vec2f) -> f32 {
  var cover = smoothstep(pixel(), -pixel(), p.y - hills(p.x));
  for (var i = 0; i < 2; i++) {
    let scale = 17.0 + 9.0 * f32(i);
    let c = floor(p.x * scale);
    let r = hash22(vec2f(c, 40.0 + f32(i) * 9.0));
    let stand = smoothstep(0.42, 0.75, soft(vec2f(c / scale * 1.7, 5.0)));
    let tall = (0.05 + 0.10 * r.x) * stand;
    let x = abs(p.x * scale - c - 0.5 - 0.3 * (r.y - 0.5));
    let v = (p.y - hills(p.x)) / max(tall, 0.001);
    let jag = 0.72 + 0.28 * fract(-v * 6.0 + r.y);
    if (v < 1.0) { cover = max(cover, smoothstep(pixel(), -pixel(), (x - 0.46 * (1.0 - v) * jag) / scale)); }
  }
  return cover;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let from_pole = p - POLE;
  let q = turn(sidereal()) * from_pole;
  let radius = length(q);
  let unit = point_size();

  let tilt = turn(0.5) * q;
  let bend = tilt.y + 0.62 + 0.14 * noise(tilt * 0.9);
  let band = exp(-bend * bend * 5.5);
  let cloud = soft_fbm(tilt * vec2f(1.8, 2.6) + 4.0, 5);
  let rift = smoothstep(0.42, 0.66, soft_fbm(tilt * vec2f(1.5, 3.4) + 31.0, 5)) * exp(-pow(bend + 0.03, 2.0) * 22.0);
  let milky = band * (0.35 + 1.25 * smoothstep(0.28, 0.82, cloud)) * (1.0 - 0.80 * rift);

  let up = saturate1((p.y + 0.85) / 1.85);
  var sky = mix(tone(1), tone(0), 1.0 - exp(-up * 3.0));
  sky += tone(2) * milky * 0.34 * (night() + 0.15 * dusk());
  var chart = mix(tone(0), tone(1), smoothstep(0.4, 1.9, length(p)) * 0.8);
  chart = mix(chart, tone(2), milky * 0.42);

  let dark = saturate1(night() + 0.45 * dusk());
  for (var k = 0; k < 4; k++) {
    let scale = 5.0 * pow(1.9, f32(k));
    let g = q * scale;
    let c = floor(g);
    for (var y = -1; y <= 1; y++) {
      for (var x = -1; x <= 1; x++) {
        if (k > 1 && (x != 0 || y != 0)) { continue; }
        let s = star_in(c + vec2f(f32(x), f32(y)), 11.0 + f32(k) * 37.0);
        let d = distance(g, s.place) / scale;
        let rank = pow(s.size, 5.0) * pow(0.62, f32(k));
        if (k > 1 && s.size < 0.35 - 0.3 * band) { continue; }
        let hue = mix(tone(4), tone(3), smoothstep(0.62, 0.95, s.warmth));
        let shake = 1.0 + 0.16 * sin(seconds() * (1.1 + 2.3 * s.warmth) + s.size * 90.0) * (1.3 - up);
        let width = unit * (0.62 + 0.75 * rank);
        let core = exp(-d * d / (width * width));
        let halo = rank * 0.060 / (1.0 + pow(d / (unit * 3.2), 2.2));
        sky += hue * (core * (0.10 + 1.6 * rank) + halo) * dark * shake;
        let dot_size = unit * (0.5 + 3.4 * rank);
        chart = mix(chart, select(tone(4), tone(3), s.warmth > 0.9), smoothstep(dot_size + pixel(), dot_size - pixel(), d) * (0.55 + 0.45 * step(0.1, rank)));
      }
    }
  }

  if (day() > 0.0) {
    let ring = abs(fract(radius / 0.34 + 0.5) - 0.5) * 0.34;
    let angle = atan2(q.y, q.x) / TAU * 24.0;
    let spoke = abs(fract(angle + 0.5) - 0.5) / 24.0 * TAU * radius;
    let hair = unit * 0.32;
    let lines = max(smoothstep(hair + pixel(), hair, ring), smoothstep(hair + pixel(), hair, spoke) * smoothstep(0.08, 0.10, radius));
    chart = mix(chart, tone(4), lines * 0.30);
    let tick = abs(fract(angle * 12.0 + 0.5) - 0.5) / 288.0 * TAU * radius;
    let rim = step(1.02, radius) * step(radius, 1.045);
    chart = mix(chart, tone(4), max(smoothstep(hair + pixel(), hair, tick) * rim, smoothstep(hair + pixel(), hair, abs(radius - 1.045))) * 0.55);

    let g = q * 5.0;
    let c = floor(g);
    var link = 0.0;
    for (var y = -1; y <= 1; y++) {
      for (var x = -1; x <= 1; x++) {
        let at = c + vec2f(f32(x), f32(y));
        let a = star_in(at, 11.0);
        for (var side = 0; side < 2; side++) {
          let next = at + select(vec2f(0.0, 1.0), vec2f(1.0, 0.0), side == 0);
          let group = soft(at * 0.31 + 4.0);
          if (hash21(at * 3.0 + f32(side) + 500.0) > smoothstep(0.35, 0.75, group)) { continue; }
          let b = star_in(next, 11.0);
          let ab = b.place - a.place;
          let h = clamp(dot(g - a.place, ab) / dot(ab, ab), 0.10, 0.90);
          link = max(link, smoothstep(hair * 1.4 + pixel(), hair * 1.4, distance(g, a.place + ab * h) / 5.0));
        }
      }
    }
    chart = mix(chart, tone(3), link * 0.75);
    chart *= 1.0 + (soft(p * vec2f(150.0, 230.0)) - 0.5) * 0.05;
  }

  let slot = floor(seconds() / 47.0);
  let chance = hash22(vec2f(slot, 77.0));
  let age = (seconds() - slot * 47.0 - 6.0 - 30.0 * chance.x) / 0.9;
  if (age > 0.0 && age < 1.0) {
    let start = vec2f((chance.y * 2.0 - 1.0) * aspect() * 0.8, 0.35 + 0.5 * chance.x);
    let way = normalize(vec2f(chance.x - 0.5, -0.35));
    let along = dot(p - start, way);
    let off = abs(dot(p - start, vec2f(-way.y, way.x)));
    let head = age * 0.75;
    let tail = smoothstep(head - 0.32, head, along) * step(along, head);
    sky += tone(4) * tail * smoothstep(unit * 1.6, 0.0, off) * sin(age * 3.14159) * dark;
  }

  var colour = mix(sky, chart, smoothstep(0.35, 0.65, day()));
  return mix(colour, tone(5), pines(p));
}
