/*
Downtown: a few blocks of a city from above, where the traffic never meets.
Houses, roofs and their shadows are baked. A frame lights the windows that are
awake and moves the cars: those on crossing streets are half a block apart, so
every one arrives at a free corner.
Colours: 0 street, 1 roof, 2 wall in light, 3 wall in shade, 4 trees, 5 lamps and windows.
---
title = "Downtown"
summary = "City blocks from above, with calm traffic and windows that follow the hour."
bake = true
fps = 20

[[palette]]
id = "limestone"
title = "Limestone"
day = ["#8f959c", "#e9e2d6", "#f3e7d3", "#b3a79c", "#6f9a63", "#ffe3a6"]
dusk = ["#4a4560", "#c99a8e", "#ffb489", "#6c5470", "#4a5f58", "#ffc56e"]
night = ["#0c1020", "#232b45", "#2f3a5c", "#141a30", "#0f2424", "#ffb54e"]

[[palette]]
id = "adobe"
title = "Adobe"
day = ["#c2a78f", "#f2d9bd", "#ee9f74", "#b5634a", "#7f9a5a", "#fff0c0"]
dusk = ["#5e3b4e", "#d8836a", "#ff8f5e", "#7a3448", "#5a5a48", "#ffd07a"]
night = ["#130a16", "#33203a", "#4a2a44", "#1e1024", "#17201c", "#ff9f45"]

[[palette]]
id = "blueprint-mint"
title = "Mint"
day = ["#8fb0b0", "#e6f2ec", "#d5ece2", "#86aeb0", "#3f8f7c", "#fff2b8"]
dusk = ["#34525f", "#a9b8ac", "#e7bf9c", "#4a6a78", "#2c5f58", "#ffd58a"]
night = ["#051318", "#12303a", "#1b444e", "#0a2028", "#07231f", "#ffd06a"]
*/

const K: f32 = 1.22;
const RISE: f32 = 1.0;
const ROAD: f32 = 0.13;
const TOP: f32 = 1.15;

fn ground(p: vec2f) -> vec2f { return vec2f(p.x + 2.0 * p.y, -p.x + 2.0 * p.y) * K + vec2f(40.3, 40.1); }
fn onto(g: vec2f, h: f32) -> vec2f {
  let q = g - vec2f(40.3, 40.1);
  return vec2f((q.x - q.y) / (2.0 * K), (q.x + q.y) / (4.0 * K) + h * RISE / (2.0 * K));
}

struct Lot { low: vec2f, high: vec2f, tall: f32, seed: vec2f }

/* A block has two by two lots, and some blocks are one park. */
fn lot(g: vec2f) -> Lot {
  let block = floor(g);
  let f = (g - block - ROAD) / (1.0 - 2.0 * ROAD);
  if (f.x < 0.0 || f.y < 0.0 || f.x > 1.0 || f.y > 1.0) { return Lot(vec2f(0.0), vec2f(0.0), -1.0, vec2f(0.0)); }
  let whole = hash22(block + 9.0);
  let half = floor(f * 2.0);
  let wide = (1.0 - 2.0 * ROAD) * 0.5;
  let low = block + ROAD + half * wide;
  if (whole.x < 0.20) { return Lot(block + ROAD, block + 1.0 - ROAD, 0.0, whole); }
  let seed = hash22(block * 2.0 + half + 300.0);
  let gap = 0.022;
  var tall = 0.16 + 0.42 * seed.x * seed.x + 0.55 * step(0.82, seed.y) * whole.y;
  return Lot(low + gap, low + wide - gap, tall, seed);
}

fn shaded(from_: vec2f, h: f32) -> f32 {
  let away = normalize(vec2f(sun_x() * 0.9 + 0.12, 0.55 - 0.25 * abs(sun_x())));
  let climb = mix(0.42, 1.9, saturate1(abs(sun_y())));
  var dark = 0.0;
  for (var i = 1; i <= 26; i++) {
    let s = f32(i) * 0.045;
    if (h + s * climb > TOP) { break; }
    let g = from_ + vec2f(away.x - away.y, away.x + away.y) * -0.707 * s;
    let l = lot(g);
    if (l.tall > h + s * climb && all(g > l.low) && all(g < l.high)) { dark = 1.0; break; }
  }
  return dark;
}

/* x: 0 street, 1 roof, 2 left wall, 3 right wall, 4 window, 5 tree, 6 grass, 7 pavement; y: shade; z: a number of its own; w: light from below. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let g0 = ground(p);
  let steps = 64;
  for (var i = 0; i < steps; i++) {
    let s = TOP * (1.0 - (f32(i) + 0.5) / f32(steps));
    let g = g0 - s * RISE;
    let l = lot(g);
    if (l.tall <= 0.0) { continue; }
    let side = (g0 - l.low) / RISE;
    let enter = min(min(side.x, side.y), l.tall);
    let leave = max(max((g0.x - l.high.x) / RISE, (g0.y - l.high.y) / RISE), 0.0);
    if (enter <= leave) { continue; }
    let at = g0 - enter * RISE;
    if (enter >= l.tall) {
      let size = l.high - l.low;
      let q = (at - l.low) / size;
      let edge = min(min(q.x, q.y), min(1.0 - q.x, 1.0 - q.y));
      let room = max(abs(q.x - 0.35 - 0.3 * l.seed.x), abs(q.y - 0.4 - 0.2 * l.seed.y)) - 0.14;
      var shade = mix(1.0, 0.62, shaded(at + 0.004, l.tall + 0.01));
      if (edge < 0.055) { shade = 1.10; }
      if (edge > 0.055 && edge < 0.085) { shade *= 0.80; }
      if (room < 0.0) { shade = 1.12; }
      if (room > 0.0 && room < 0.05 && q.x < 0.6) { shade *= 0.84; }
      return vec4f(1.0, shade * (0.92 + 0.12 * l.seed.x), l.seed.y, 0.0);
    }
    let left = side.x < side.y;
    let along = select(at.x - l.low.x, at.y - l.low.y, left);
    let wide = l.high.x - l.low.x;
    let n = 5.0;
    let c = floor(along / wide * n);
    let u = fract(along / wide * n) - 0.5;
    let floor_ = 0.062;
    let r = floor((l.tall - enter) / floor_);
    let v = fract((l.tall - enter) / floor_) - 0.55;
    let id = hash22(vec2f(c + 7.0 * r + select(0.0, 400.0, left), l.seed.x * 900.0));
    let kind = select(3.0, 2.0, left);
    let low_light = exp(-enter * 7.0);
    if (enter > 0.045 && l.tall - enter > 0.014 && abs(u) < 0.27 && abs(v) < 0.29) { return vec4f(4.0, select(0.0, 1.0, left), id.x, low_light); }
    var shade = 0.96 + 0.05 * step(v, -0.42);
    let band = step(l.tall - enter, 0.014);
    shade += 0.14 * band;
    return vec4f(kind, shade * (0.90 + 0.18 * l.seed.y), l.seed.y, low_light);
  }
  let l = lot(g0);
  let dark = shaded(g0, 0.0);
  let light = 1.0 - 0.42 * dark;
  if (l.tall == 0.0) {
    let base = floor(g0 * 7.0);
    for (var y = -2; y <= 0; y++) { for (var x = -2; x <= 0; x++) {
      let c = base + vec2f(f32(x), f32(y));
      let r = hash22(c + 70.0);
      if (r.x < 0.42) { continue; }
      let at = (c + 0.3 + 0.4 * r) / 7.0;
      if (any(at < l.low + 0.045) || any(at > l.high - 0.045)) { continue; }
      let radius = 0.018 + 0.012 * r.y;
      let d = (p - onto(at, 0.10)) / radius;
      if (dot(d, d) < 1.0) {
        let ball = 0.80 + 0.30 * d.y + 0.22 * d.x * sign(sun_x() + 0.01) + 0.10 * noise(d * 2.4 + r * 40.0);
        return vec4f(5.0, ball * (1.0 - 0.25 * dark), r.y, 0.0);
      }
    } }
    let q = (g0 - l.low) / (l.high - l.low);
    let path = min(abs(q.x - q.y), abs(q.x + q.y - 1.0));
    if (path < 0.035 || length(q - 0.5) < 0.12) { return vec4f(7.0, light, 0.0, 0.3); }
    return vec4f(6.0, light * (1.0 + 0.08 * noise(g0 * 14.0)), 0.0, 0.2);
  }
  let f = abs(g0 - round(g0));
  if (f.x > 0.098 && f.y > 0.098) { return vec4f(7.0, light, 0.0, 0.6); }
  /* Lines in the middle of a street and stripes before a corner. */
  var mark = 0.0;
  let corner = max(f.x, f.y);
  let small = min(f.x, f.y);
  let run = select(g0.x, g0.y, f.x < f.y);
  if (small < 0.0035 && corner > 0.17) { mark = step(0.5, fract(run * 14.0)); }
  if (corner > 0.112 && corner < 0.146 && small < 0.088) { mark = step(0.5, fract(small * 45.0)); }
  return vec4f(0.0, light + 0.55 * mark, 0.0, 1.0);
}

fn awake() -> f32 {
  let h = select(hour(), hour() + 24.0, hour() < 12.0);
  let evening = smoothstep(16.0, 19.0, h) * (1.0 - 0.80 * smoothstep(21.5, 25.5, h));
  return 0.66 * evening + 0.30 * smoothstep(28.5, 30.0, h) * (1.0 - smoothstep(31.0, 32.5, h));
}

/* One street: along it u, across it v. x: body, y: head lamps, z: tail lamps, w: roof of the car. */
fn cars(u: f32, v: f32, street: f32, phase: f32) -> vec4f {
  let way = select(-1.0, 1.0, v < 0.0);
  let lane = v + way * 0.047;
  let run = u * way - seconds() * 0.045 - phase;
  let id = floor(run);
  let r = hash22(vec2f(id, street * 3.0 + way + 50.0));
  if (r.x < 0.30) { return vec4f(0.0); }
  let x = run - id - 0.10 - 0.26 * r.y;
  let y = abs(lane);
  let edge = pixel() * K;
  let body = smoothstep(edge, -edge, max(abs(x) - 0.040, y - 0.019));
  let cabin = smoothstep(edge, -edge, max(abs(x + 0.006) - 0.020, y - 0.015));
  let ahead = x - 0.040;
  let beam = exp(-y * y * 1400.0 / (1.0 + max(ahead, 0.0) * 22.0)) * smoothstep(-0.004, 0.006, ahead) * exp(-max(ahead, 0.0) * 13.0);
  let behind_ = -x - 0.036;
  let tail = exp(-y * y * 2200.0 - max(behind_, 0.0) * max(behind_, 0.0) * 1500.0) * smoothstep(-0.008, 0.0, behind_);
  return vec4f(body * (0.55 + 0.45 * r.x + 0.5 * step(0.8, r.y)), beam, tail, cabin);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let b = baked(uv);
  let kind = floor(b.x + 0.5);
  let dark = 1.0 - day();
  let lamp = tone(5);
  var colour: vec3f;
  if (kind < 0.5) {
    let g = ground(p);
    colour = tone(0) * b.y;
    let f = g - round(g);
    let street = round(g);
    let spots = exp(-pow(abs(fract(g.x * 4.0) - 0.5) * 2.0, 2.0) * 1.5) + exp(-pow(abs(fract(g.y * 4.0) - 0.5) * 2.0, 2.0) * 1.5);
    colour += lamp * dark * (0.05 + 0.055 * spots) * mix(0.7, 1.0, night());
    var car = vec4f(0.0);
    if (abs(f.y) < 0.09) { car = cars(g.x, f.y, street.y, 0.0); }
    if (abs(f.x) < 0.09) { car = max(car, cars(g.y, f.x, street.x + 90.0, 0.5)); }
    let paint_ = mix(tone(3), tone(2), saturate1(car.x)) * mix(1.0, 0.75, night());
    colour = mix(colour, paint_, min(car.x * 1.8, 1.0));
    colour = mix(colour, tone(0) * 0.45, car.w * 0.75);
    colour += mix(lamp, vec3f(1.0), 0.45) * car.y * (0.05 + 0.75 * dark);
    colour += vec3f(0.9, 0.05, 0.03) * car.z * (0.12 + 0.75 * dark);
  } else {
    if (kind < 1.5) { colour = mix(tone(1), tone(2), 0.75 * step(0.62, fract(b.z * 9.0))) * b.y; }
    else if (kind < 3.5) {
      let left_lit = saturate1(0.5 - 0.62 * sun_x() - 0.30 * (1.0 - abs(sun_x())));
      let lit = select(1.0 - left_lit, left_lit, kind < 2.5);
      let own = fract(b.z * 9.0);
      let wall = mix(tone(3), mix(tone(2), tone(1), 0.8 * step(own, 0.34)), 0.08 + 0.88 * lit);
      colour = mix(wall, mix(tone(3), tone(2), 0.35) * (0.62 + 0.5 * lit), 0.75 * step(0.80, own)) * b.y;
    } else if (kind < 4.5) {
      let left_lit = saturate1(0.5 - 0.62 * sun_x() - 0.30 * (1.0 - abs(sun_x())));
      let lit = select(1.0 - left_lit, left_lit, b.y > 0.5);
      let glass = mix(mix(tone(3), tone(0), 0.55) * 0.62, tone(1), 0.22 * lit * day());
      let share = awake();
      let on = smoothstep(share + 0.012, share - 0.012, b.z);
      colour = mix(glass, lamp * (0.62 + 0.5 * fract(b.z * 37.0)), on);
    } else if (kind < 5.5) { colour = tone(4) * b.y * (0.94 + 0.12 * b.z); }
    else if (kind < 6.5) { colour = mix(tone(4), tone(1), 0.22) * b.y; }
    else { colour = mix(tone(0), tone(1), 0.45) * b.y; }
    colour += lamp * b.w * dark * 0.085;
  }
  /* The shade of a passing cloud, wide and faint. */
  let cloud = smoothstep(0.45, 0.75, soft_fbm(p * 0.55 + vec2f(seconds() * 0.006, seconds() * 0.003), 2));
  colour *= 1.0 - 0.16 * cloud * day();
  let edge = length(p / vec2f(aspect(), 1.0));
  return colour * (1.0 - 0.22 * smoothstep(0.7, 1.4, edge) * dark);
}
