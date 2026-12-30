/*
Riverside: a city across the water, whose windows keep the hours of the people in them.
Four rows of buildings are baked with one number for each window. A frame lights
the windows that are awake at this hour, moves the cars and stirs the river.
Colours: 0 high sky, 1 haze at the horizon, 2 far buildings, 3 near buildings and bridge, 4 window light, 5 sun or moon.
---
title = "Riverside"
summary = "A city across a river, where the windows light up and go out with the hour."
bake = true
fps = 20

[[palette]]
id = "harbour-steel"
title = "Harbour Steel"
day = ["#6f9fc2", "#dfe7e6", "#9fb1bd", "#3f5262", "#fff3d6", "#fffdf2"]
dusk = ["#39406e", "#f0a27e", "#7d6a86", "#241f33", "#ffc878", "#ffdca6"]
night = ["#050912", "#1c2a42", "#141d2e", "#04070d", "#ffc26e", "#dbe6f5"]

[[palette]]
id = "brick"
title = "Brick"
day = ["#8fb3bf", "#f2e6d4", "#c39a84", "#6b3a2f", "#fff0cf", "#fffaf0"]
dusk = ["#54406a", "#f5936b", "#9a5a56", "#331820", "#ffc070", "#ffd49a"]
night = ["#0a070e", "#33222c", "#24161d", "#0a0508", "#ffb45e", "#f0ddd2"]

[[palette]]
id = "jade"
title = "Jade"
day = ["#7fb5ad", "#e6efe2", "#8fb3a6", "#2c4f4c", "#fff6d8", "#fffff4"]
dusk = ["#22505c", "#e8b98c", "#5c7d78", "#14282c", "#ffd58c", "#ffe3b4"]
night = ["#030b0d", "#11343a", "#0c2428", "#02080a", "#ffcf80", "#cfeee6"]
*/

const WATER: f32 = -0.40;
const DECK: f32 = -0.262;

fn city_base(k: f32) -> f32 { return WATER + 0.045 - 0.012 * k; }

/* x: row or -1, y: shade of the building, z: how much window is here, w: when that window sleeps. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  if (p.y < WATER - 0.02) { return vec4f(-1.0, 0.0, 0.0, 0.0); }
  for (var i = 3; i >= 0; i--) {
    let k = f32(i);
    let wide = mix(0.075, 0.17, k / 3.0);
    for (var j = 1; j >= 0; j--) {
      let g = p.x / wide + k * 7.31 + f32(j) * 0.5;
      let id = floor(g);
      let r = hash22(vec2f(id, k * 17.0 + f32(j) * 5.0));
      let s = hash22(vec2f(id + 400.0, k * 17.0 + f32(j) * 5.0));
      let half = 0.5 * wide * (0.62 + 0.36 * r.y);
      let x = (g - id - 0.5) * wide;
      let world = p.x - x;
      let hill = exp(-pow((world - 0.35) * 1.15, 2.0)) + 0.55 * exp(-pow((world + 1.15) * 1.7, 2.0));
      var tall = mix(0.30, 0.13, k / 3.0) * (0.45 + 0.75 * r.x * r.x) + hill * mix(0.62, 0.10, k / 3.0) * (0.25 + 0.75 * r.x);
      tall *= 1.0 - 0.18 * f32(j);
      let y = p.y - city_base(k);
      let step_ = tall * (0.70 + 0.2 * s.x);
      let inner = select(half, half * (0.55 + 0.25 * s.y), s.x > 0.45);
      var inside = min(half - abs(x), step_ - y);
      inside = max(inside, min(inner - abs(x), tall - y));
      if (s.y > 0.72 && k < 2.5) {
        let mast = tall + 0.09 + 0.07 * r.x;
        inside = max(inside, min(0.0028 - abs(x), mast - y));
      }
      let cover = smoothstep(-pixel() * 0.6, pixel() * 0.6, inside);
      if (cover > 0.5) {
        let floor_ = mix(0.0135, 0.019, k / 3.0);
        let bay = floor_ * mix(0.72, 1.5, s.x);
        let w = vec2f(x / bay + 0.5 * step(0.5, s.y), y / floor_);
        let c = floor(w);
        let f = w - c;
        let edge = pixel() / floor_ * 0.6;
        let pane = smoothstep(0.20 - edge, 0.20 + edge, f.x) * smoothstep(0.80 + edge, 0.80 - edge, f.x)
          * smoothstep(0.30 - edge, 0.30 + edge, f.y) * smoothstep(0.80 + edge, 0.80 - edge, f.y);
        let room = step(0.007, inside) * step(0.02, y);
        let habit = hash22(c + vec2f(id * 31.0 + k * 97.0, f32(j) * 53.0));
        let sleeps = saturate1(habit.x * 0.86 + 0.14 * r.y + 0.10 * step(0.8, habit.y));
        return vec4f(k, r.y * 0.7 + 0.3 * f32(j), pane * room, sleeps);
      }
    }
  }
  return vec4f(-1.0, 0.0, 0.0, 0.0);
}

/* The share of windows that are lit: most of them after dinner, few at three, some before work. */
fn awake() -> f32 {
  let h = select(hour(), hour() + 24.0, hour() < 12.0);
  let evening = smoothstep(17.0, 21.0, h) * (1.0 - 0.82 * smoothstep(22.0, 26.0, h));
  let morning = 0.30 * smoothstep(28.5, 30.5, h);
  return (0.52 * evening + morning) * (1.0 - smoothstep(30.8, 32.5, h));
}

fn moon() -> vec2f { return vec2f(sun_x() * aspect() * 0.72, mix(-0.18, 0.74, abs(sun_y()))); }

fn sky(p: vec2f) -> vec3f {
  let up = saturate1((p.y - WATER) / (1.0 - WATER));
  var colour = mix(tone(1), tone(0), 1.0 - exp(-up * 2.1));
  let d = distance(p, moon());
  colour = mix(colour, tone(5), 0.55 * exp(-d * 2.4) * (1.0 - 0.75 * night()));
  let radius = mix(0.062, 0.042, night());
  colour = mix(colour, tone(5), 0.95 * smoothstep(radius + pixel() * 1.5, radius - pixel() * 1.5, d));
  let drift = vec2f(p.x * 0.7 - seconds() * 0.0025, p.y * 3.4);
  let cloud = smoothstep(0.50, 0.86, soft_fbm(drift + 3.0, 4)) * smoothstep(0.02, 0.4, up);
  colour = mix(colour, mix(tone(1), tone(5), 0.45), cloud * mix(0.5, 0.10, night()));
  if (night() > 0.0) { colour += tone(5) * stars(p) * 0.55 * night() * smoothstep(0.25, 0.7, up) * (1.0 - cloud); }
  return colour;
}

fn place(p: vec2f) -> vec2f { return vec2f((p.x / aspect() + 1.0) * 0.5, (1.0 - p.y) * 0.5); }

fn town(p: vec2f, layer: vec4f) -> vec3f {
  let k = layer.x;
  let near = k / 3.0;
  let low = exp(-max(p.y - WATER, 0.0) * mix(3.0, 6.0, near));
  var colour = mix(tone(2), tone(3), 0.16 + 0.62 * near) * (0.82 + 0.36 * layer.y);
  colour = mix(colour, tone(1), mix(0.55, 0.06, near) + 0.24 * low * (1.0 - near * 0.6));
  let glass = mix(tone(0), tone(1), 0.6) * mix(0.9, 0.5, near);
  colour = mix(colour, glass, layer.z * 0.35 * (1.0 - night()));
  let share = awake();
  let lit = layer.z * smoothstep(share + 0.012, share - 0.012, layer.w);
  let warm = mix(tone(4), tone(5), 0.55 * step(0.6, fract(layer.w * 37.0)));
  return mix(colour, warm, lit * mix(0.62, 0.92, near));
}

/* Lamps and cars on the bridge. The light of a car is short, and longer in the water. */
fn traffic(x: f32) -> vec3f {
  var sum = vec3f(0.0);
  for (var i = 0; i < 2; i++) {
    let way = f32(i) * 2.0 - 1.0;
    let g = x / 0.115 - way * seconds() * 0.21 + f32(i) * 9.4;
    let c = floor(g);
    let r = hash22(vec2f(c, 91.0 + f32(i)));
    let busy = step(r.y, mix(0.16, 0.62, smoothstep(5.0, 8.0, hour()) * (1.0 - smoothstep(20.0, 24.0, hour()))));
    let d = (g - c - 0.25 - 0.5 * r.x) * 0.115;
    let body = exp(-d * d / 0.000022);
    sum += busy * body * select(vec3f(0.95, 0.10, 0.05), vec3f(1.0, 0.90, 0.70), i == 1);
  }
  return sum;
}

fn cable(x: f32) -> f32 {
  let span = 1.12;
  let u = abs(abs(x + 0.42) - span * 0.5);
  let half = span * 0.5;
  if (abs(x + 0.42) > span * 0.5) {
    return DECK + 0.012 + 0.44 * pow(saturate1(1.0 - u / (span * 0.72)), 2.0);
  }
  return DECK + 0.02 + 0.432 * pow(u / half - 1.0, 2.0);
}

fn bridge(p: vec2f, blur: f32) -> vec4f {
  let e = pixel() * 0.7 + blur;
  let span = 1.12;
  let u = p.x + 0.42;
  var solid = smoothstep(e, -e, abs(p.y - DECK) - 0.0085);
  let tower = abs(abs(u) - span * 0.5);
  let top = DECK + 0.462;
  let leg = smoothstep(e, -e, abs(tower - 0.013) - 0.0052) * step(p.y, top) * step(WATER - 0.03, p.y);
  let bars = smoothstep(e, -e, tower - 0.016) * smoothstep(e, -e, abs(fract((p.y - DECK) / 0.112) - 0.5) * 0.112 - 0.0042) * step(p.y, top) * step(DECK, p.y);
  solid = max(solid, max(leg, bars));
  let line = cable(p.x);
  solid = max(solid, smoothstep(e, -e, abs(p.y - line) - 0.0022) * step(DECK, p.y));
  let hang = abs(fract(u / 0.04) - 0.5) * 0.04;
  solid = max(solid, 0.34 * smoothstep(0.0012 + e, 0.0, 0.02 - hang) * step(p.y, line) * step(DECK, p.y));
  let lamp = (fract(u / 0.16) - 0.5) * 0.16;
  let glow = exp(-(lamp * lamp + pow(p.y - DECK - 0.03, 2.0)) / 0.00006) + 0.25 * exp(-(lamp * lamp + pow(p.y - DECK - 0.03, 2.0)) / 0.0011);
  let red = exp(-(tower * tower + pow(p.y - top - 0.006, 2.0)) / 0.00003) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(seconds() * 1.1), 3.0));
  return vec4f(solid, glow, red, 0.0);
}

fn view(p: vec2f, layer: vec4f, blur: f32) -> vec3f {
  var colour: vec3f;
  if (layer.x < -0.5) { colour = sky(p); } else { colour = town(p, layer); }
  let on = 1.0 - smoothstep(0.0, 0.75, day());
  let b = bridge(p, blur);
  colour = mix(colour, mix(tone(3) * 0.8, tone(1), 0.10), b.x);
  colour += on * (tone(4) * b.y * 0.9 + vec3f(1.0, 0.08, 0.03) * b.z * 0.8);
  let road = exp(-pow((p.y - DECK - 0.013) / (0.0045 + blur), 2.0));
  colour += traffic(p.x) * road * mix(0.12, 0.95, on);
  return colour;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  if (p.y > WATER) { return view(p, baked(uv), 0.0); }
  let t = seconds();
  let deep = WATER - p.y;
  let far = 1.0 / (deep + 0.05);
  let w = noise(vec2f(p.x * 5.0 + t * 0.05, far * 2.6 + t * 0.32)) + 0.5 * noise(vec2f(p.x * 13.0 - t * 0.08, far * 6.0 + t * 0.55));
  let shake = vec2f(0.010, 0.050) * w * (0.25 + deep * 1.6);
  let q = vec2f(p.x + shake.x, WATER + deep * 1.02 + shake.y + 0.004);
  let reach = 0.012 + 0.10 * deep;
  var sum = vec3f(0.0);
  for (var i = 0; i < 4; i++) {
    let s = q + vec2f(0.0, (f32(i) - 1.5) * reach);
    let a = vec2f(s.x, max(s.y, WATER + 0.002));
    sum += view(a, baked(place(a)), 0.006 + deep * 0.03);
  }
  var colour = sum * 0.25;
  colour = mix(colour, mix(tone(3), tone(0), 0.5) * 0.7, 0.26 + 0.30 * saturate1(deep * 1.6));
  colour += tone(5) * 0.05 * smoothstep(0.35, 0.9, w) * (1.0 - night() * 0.7);
  let bank = smoothstep(0.012, 0.0, deep);
  return mix(colour, tone(3) * 0.55, bank * 0.75);
}
