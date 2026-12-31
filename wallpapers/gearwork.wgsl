/*
Gearwork: the going train of a watch, at the speed of a real one.
Every wheel drives the small pinion of the next, and all teeth meet. The second
wheel from the right turns once a minute, the large one in the middle once an hour.
Colours: 0 plate, 1 light on the plate, 2 brass, 3 light on brass, 4 steel, 5 jewels.
---
title = "Gearwork"
summary = "The wheels of a watch, turning at the speed of a real one."
bake = true
fps = 24

[[palette]]
id = "brass"
title = "Brass"
day = ["#c9ccd0", "#ffffff", "#c99a45", "#fff0c0", "#8f98a6", "#c8143c"]
dusk = ["#6e6070", "#ffc79a", "#b9792f", "#ffd48c", "#6a6478", "#c01238"]
night = ["#12141d", "#5a6a94", "#4e3c22", "#d8a860", "#2c3244", "#a01030"]

[[palette]]
id = "rose-gold"
title = "Rose Gold"
day = ["#2e2f36", "#8a8d9a", "#d08c70", "#ffe6d6", "#9aa0ac", "#2a5fc0"]
dusk = ["#2a2028", "#a8707a", "#c07458", "#ffcaa8", "#7a707c", "#3458b8"]
night = ["#08080c", "#3c4058", "#54342c", "#d89a80", "#2a2e3a", "#2444a0"]

[[palette]]
id = "blued"
title = "Blued Steel"
day = ["#dfe3e2", "#ffffff", "#5a7fae", "#e6f2ff", "#c0a060", "#0f9a80"]
dusk = ["#706c80", "#ffd2b0", "#4a5f98", "#ffd8c8", "#a87c48", "#12907c"]
night = ["#0e1218", "#4c6480", "#20365c", "#9cc0f0", "#4a3c24", "#0c7464"]
*/

struct Wheel { at: vec2f, radius: f32, teeth: f32, angle: f32, arms: f32 }

const C1: vec2f = vec2f(-0.52, 0.10);
const A0: f32 = 3.45;
const A1: f32 = -0.52;
const A2: f32 = 0.60;
const A3: f32 = 0.95;

fn way(a: f32) -> vec2f { return vec2f(cos(a), sin(a)); }

/* The angle at which a pinion meets the wheel that drives it: a tooth of one in a gap of the other. */
fn meet(a: f32, driver: f32, teeth: f32, small: f32) -> f32 {
  return a + TAU * 0.5 + ((a - driver) * teeth - TAU * 0.5) / small;
}

/* x cover, y height of the edge for light, z distance from the middle in parts of the radius. */
fn wheel(p: vec2f, w: Wheel, e: f32) -> vec3f {
  let q = p - w.at;
  let r = length(q);
  let tall = 2.2 * w.radius / w.teeth;
  if (r > w.radius + tall + e) { return vec3f(0.0); }
  let a = atan2(q.y, q.x) - w.angle;
  let wave = cos(a * w.teeth);
  let tooth = w.radius - 0.55 * tall + tall * smoothstep(-0.55, 0.55, wave);
  let rim = smoothstep(e, -e, r - tooth);
  if (w.arms < 1.0) { return vec3f(rim, wave, r / w.radius); }
  let inside = max(w.radius * 0.80 - r, 0.0);
  let hub = r - w.radius * 0.20;
  let sector = (fract(a * w.arms / TAU + 0.5) - 0.5) * TAU / w.arms;
  let arm = abs(sin(sector)) * r - w.radius * mix(0.062, 0.040, saturate1(r / w.radius));
  let open = min(min(w.radius * 0.80 - r, hub), arm);
  let corner = w.radius * 0.05;
  let hole = smoothstep(-e, e, open - corner * 0.15);
  return vec3f(rim * (1.0 - hole * step(0.0, inside)), open / w.radius, r / w.radius);
}

fn escape(p: vec2f, w: Wheel, e: f32) -> vec3f {
  let q = p - w.at;
  let r = length(q);
  if (r > w.radius + e) { return vec3f(0.0); }
  let a = atan2(q.y, q.x) - w.angle;
  let u = fract(a * w.teeth / TAU);
  let tooth = w.radius * mix(0.80, 1.0, pow(u, 2.6) * smoothstep(1.0, 0.94, u));
  let rim = smoothstep(e, -e, r - tooth);
  let sector = (fract(a * w.arms / TAU + 0.5) - 0.5) * TAU / w.arms;
  let arm = abs(sin(sector)) * r - w.radius * 0.055;
  let open = min(min(w.radius * 0.68 - r, r - w.radius * 0.22), arm);
  return vec3f(rim * (1.0 - smoothstep(-e, e, open)), open / w.radius, r / w.radius);
}

fn light_way() -> f32 { return atan2(0.35 + abs(sun_y()), sun_x() * 1.3 + 0.0001); }

/* Turned metal: light runs in two fans from the middle, as on a brushed disc. */
fn turned(q: vec2f, r: f32, base: vec3f, bright: vec3f) -> vec3f {
  let a = atan2(q.y, q.x);
  let fan = pow(abs(cos(a - light_way())), 9.0) + 0.45 * pow(abs(cos(a - light_way() - 1.15)), 24.0);
  let line = soft(vec2f(r * 260.0, 3.0)) - 0.5;
  return base * (0.60 + 0.12 * line) + bright * (0.34 * fan * (1.0 + 0.35 * line));
}

/* The plate with its stripes, two screws and the sinks of the jewels. rgb colour, a unused. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let q = turn(-0.42) * p;
  let s = q.x / 0.17;
  let f = fract(s);
  let arc = noise(vec2f((q.y + 0.5 * f * f) * 1.2, floor(s))) * 0.12;
  let grain = soft(vec2f(q.x * 420.0, q.y * 9.0)) - 0.5;
  var c = mix(tone(0) * 0.66, mix(tone(0), tone(1), 0.36), pow(f, 1.7)) * (1.0 + 0.07 * grain + arc);
  let sheen = exp(-pow(dot(p, vec2f(sin(light_way()), -cos(light_way()))) * 0.9, 2.0));
  c *= 0.62 + 0.55 * sheen;
  for (var i = 0; i < 4; i++) {
    let at = array<vec2f, 4>(vec2f(-1.42, 0.80), vec2f(0.56, 0.76), vec2f(1.52, -0.62), vec2f(-0.20, -0.86))[i];
    let d = p - at;
    let r = length(d);
    let R = 0.062;
    c *= 1.0 - 0.5 * smoothstep(R * 1.5, R, r);
    let slot = smoothstep(0.009 + pixel(), 0.009 - pixel(), abs(dot(d, way(1.1 + f32(i) * 1.7))));
    let head = turned(d, r, tone(4) * 0.8, tone(1)) * (1.0 - 0.72 * slot);
    c = mix(c, head * mix(1.0, 0.72, smoothstep(R * 0.84, R, r)), smoothstep(R + pixel(), R - pixel(), r));
  }
  return vec4f(c, 1.0);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let e = pixel();
  let minutes = seconds() / 60.0;
  /* Ratios of a real train: 80 to 10, 75 to 10 and 80 to 8 teeth. */
  let centre = -TAU * minutes / 60.0;
  let third = meet(A1, centre, 80.0, 10.0);
  let fourth = meet(A2, third, 75.0, 10.0);
  let last = meet(A3, fourth, 80.0, 8.0);
  let c2 = C1 + way(A1) * 0.90;
  let c3 = c2 + way(A2) * 0.68;
  let c4 = c3 + way(A3) * 0.572;
  let c0 = C1 - way(A0 - TAU * 0.5) * 1.65;
  let barrel = A0 - TAU * 0.5 - ((A0 - centre) * 12.0 - TAU * 0.5) / 120.0;
  var pinions = array<Wheel, 5>(
    Wheel(c0, 0.0, 12.0, 0.0, 0.0), Wheel(C1, 0.150, 12.0, centre, 0.0), Wheel(c2, 0.100, 10.0, third, 0.0),
    Wheel(c3, 0.080, 10.0, fourth, 0.0), Wheel(c4, 0.052, 8.0, last, 0.0));
  var wheels = array<Wheel, 5>(
    Wheel(c0, 1.50, 120.0, barrel, 0.0), Wheel(C1, 0.80, 80.0, centre, 5.0), Wheel(c2, 0.60, 75.0, third, 5.0),
    Wheel(c3, 0.52, 80.0, fourth, 4.0), Wheel(c4, 0.30, 15.0, last, 4.0));
  var colour = baked(uv).rgb;
  let away = -way(light_way()) * vec2f(1.0, 1.0);
  for (var i = 0; i < 5; i++) {
    let w = wheels[i];
    let reach = length(p - w.at);
    if (reach > w.radius * 1.06 + 0.12) { continue; }
    let drop = away * (0.030 + 0.012 * f32(i));
    let blur = 0.020 + 0.006 * f32(i);
    var under: vec3f;
    if (i == 4) { under = escape(p - drop, w, blur); } else { under = wheel(p - drop, w, blur); }
    colour *= 1.0 - 0.58 * under.x;
    if (i > 0) {
      let pin = pinions[i];
      let c = wheel(p, pin, e);
      if (c.x > 0.0) {
        let steel = turned(p - pin.at, reach, tone(4) * (0.62 + 0.30 * c.y), tone(1));
        colour = mix(colour, steel, c.x);
      }
    }
    var top: vec3f;
    if (i == 4) { top = escape(p, w, e); } else { top = wheel(p, w, e); }
    if (top.x > 0.0) {
      var metal: vec3f;
      if (i == 4) { metal = turned(p - w.at, reach, tone(4) * 1.05, tone(1)); } else { metal = turned(p - w.at, reach, tone(2), tone(3)); }
      if (i == 0) {
        let ring = smoothstep(0.012, 0.0, abs(top.z - 0.86)) + smoothstep(0.012, 0.0, abs(top.z - 0.62));
        metal *= 1.0 - 0.35 * ring;
      } else {
        let edge = smoothstep(-0.020, -0.004, top.y) * step(top.z, 0.82);
        let q = (p - w.at) / max(reach, 0.001);
        metal *= 1.0 + 0.42 * edge * dot(q, way(light_way()));
        metal *= 1.0 - 0.22 * smoothstep(0.010, 0.0, abs(top.z - 0.90));
      }
      colour = mix(colour, metal, top.x);
    }
    /* The arbor turns in a ruby with a polished setting. */
    let size = mix(0.050, 0.034, f32(i) / 4.0);
    let mount = smoothstep(size * 1.42 + e, size * 1.42 - e, reach);
    colour = mix(colour, turned(p - w.at, reach, tone(2) * 1.1, tone(3)), mount);
    let stone = smoothstep(size + e, size - e, reach);
    let q = (p - w.at) / size;
    let gleam = exp(-dot(q - way(light_way()) * 0.5, q - way(light_way()) * 0.5) * 9.0);
    let deep = exp(-dot(q + way(light_way()) * 0.5, q + way(light_way()) * 0.5) * 3.0);
    colour = mix(colour, tone(5) * (0.55 + 0.85 * deep) + tone(1) * 0.55 * gleam, stone);
    colour = mix(colour, tone(4) * 0.9 + tone(1) * 0.25 * gleam, smoothstep(size * 0.40 + e, size * 0.40 - e, reach));
  }
  let drift = soft_fbm(vec2f(p.x * 0.5 - seconds() * 0.012, p.y * 0.6), 2);
  return colour * (0.86 + 0.26 * drift);
}
