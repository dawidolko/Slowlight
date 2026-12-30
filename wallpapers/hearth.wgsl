/*
Hearth: a mountain village in winter, with a fire in every house.
Six rows of houses and firs climb a hillside and are baked. Each frame lets the
snow fall, the smoke rise and the windows glow for as long as people are awake.
Colours: 0 high sky, 1 low sky and mist, 2 snow in light, 3 snow in shade, 4 wood, 5 window light.
---
title = "Hearth"
summary = "A snowed-in village whose windows go out one after another."
bake = true
fps = 20

[[palette]]
id = "blue-hour"
title = "Blue Hour"
day = ["#9fb9d0", "#e8eff4", "#ffffff", "#bccbdc", "#6b4a38", "#ffe2a8"]
dusk = ["#36457c", "#c79aa8", "#c4bcd8", "#66709c", "#33262f", "#ffbe68"]
night = ["#060b1c", "#182848", "#4a5f8a", "#1a2848", "#0a0a12", "#ffb04e"]

[[palette]]
id = "alpenglow"
title = "Alpenglow"
day = ["#a9bfd6", "#f7ece6", "#fffdfb", "#d3c6cf", "#7a4630", "#ffe0a0"]
dusk = ["#4d3a70", "#ff9e86", "#ffc4b4", "#96648a", "#3a1f28", "#ffc66a"]
night = ["#0b0818", "#2e2040", "#66507c", "#2a1d3e", "#0d080e", "#ffae52"]

[[palette]]
id = "evergreen"
title = "Evergreen"
day = ["#a4c0bd", "#ecf2ec", "#fcfffc", "#b4cbc4", "#4d4a36", "#fff0b4"]
dusk = ["#2c5058", "#e0b48e", "#c8d0c0", "#5f8082", "#24262a", "#ffd07c"]
night = ["#030c10", "#10323a", "#4a7078", "#12323a", "#05090b", "#ffc468"]
*/

const ROWS: i32 = 6;

fn slope(x: f32, k: f32) -> f32 {
  let level = mix(0.16, -0.98, pow(k, 0.82));
  return level + mix(0.10, 0.11, k) * noise(vec2f(x * mix(1.5, 0.7, k) + k * 13.0, k * 7.0)) + 0.10 * (1.0 - k) * x * x / aspect();
}

fn scale_of(k: f32) -> f32 { return mix(0.052, 0.235, pow(k, 1.25)); }

struct House { at: vec2f, half: f32, wall: f32, roof: f32, seed: vec2f, here: f32 }

fn house(id: f32, k: f32) -> House {
  let size = scale_of(k);
  let wide = size * 2.15;
  let r = hash22(vec2f(id, 60.0 + k * 77.0));
  let s = hash22(vec2f(id, 260.0 + k * 77.0));
  let x = (id + 0.5 + 0.34 * (r.x - 0.5)) * wide;
  let half = size * (0.40 + 0.17 * r.y);
  let empty = step(0.40, s.x) * step(abs(x / aspect() - 0.05 * k), 1.2);
  return House(vec2f(x, slope(x, k) - size * 0.05), half, size * (0.40 + 0.22 * s.y), size * (0.52 + 0.14 * r.x), r, empty);
}

/* x: 0 sky, 1 snow, 2 roof, 3 wall, 4 window, 5 tree, 6 chimney; y: row; z: shade; w: when a window goes dark. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  for (var i = ROWS - 1; i >= 0; i--) {
    let k = f32(i) / f32(ROWS - 1);
    let size = scale_of(k);
    let wide = size * 2.15;
    let land = slope(p.x, k);
    if (p.y > land + size * 2.6) { continue; }
    let base = floor(p.x / wide);
    /* Firs stand before and between the houses. */
    for (var j = -1; j <= 1; j++) {
      for (var m = 0; m < 2; m++) {
        let id = base * 2.0 + f32(j) * 2.0 + f32(m);
        let r = hash22(vec2f(id, 510.0 + k * 31.0));
        if (r.x > 0.52) { continue; }
        let x = (id + 0.5 + 0.6 * (r.y - 0.5)) * wide * 0.5;
        let tall = size * (0.95 + 1.25 * r.y);
        let v = (p.y - slope(x, k) + size * 0.10) / tall;
        if (v < 0.0 || v > 1.0) { continue; }
        let tier = fract(-v * 6.5 + r.x * 3.0);
        let half = tall * 0.215 * pow(1.0 - v, 0.9) * (0.62 + 0.42 * tier) + tall * 0.006;
        let dx = p.x - x;
        if (abs(dx) < half) {
          let load = smoothstep(0.55, 0.10, tier) * smoothstep(-0.9, 0.3, 0.55 - abs(dx) / half + 0.4 * noise(p / size * 9.0));
          return vec4f(5.0, k, load, 0.0);
        }
      }
    }
    for (var j = -1; j <= 1; j++) {
      let h = house(base + f32(j), k);
      if (h.here < 0.5) { continue; }
      let q = p - h.at;
      let eave = h.half * 1.24;
      let up = (q.y - h.wall) / h.roof;
      let line = eave * (1.0 - up);
      let chimney_x = h.half * (0.42 * sign(h.seed.x - 0.5));
      if (abs(q.x - chimney_x) < size * 0.050 && q.y < h.wall + h.roof * 0.98 && q.y > h.wall + h.roof * 0.35 && abs(q.x) > line * 0.985) {
        return vec4f(select(6.0, 2.0, q.y > h.wall + h.roof * 0.93), k, 0.8, 0.0);
      }
      if (q.y > h.wall - size * 0.035 && up < 1.0 && abs(q.x) < line + size * 0.012) {
        let thick = (line - abs(q.x)) / eave;
        if (thick < 0.17) { return vec4f(2.0, k, 0.75 + 0.25 * step(q.x, 0.0), 0.0); }
        let gable_window = max(abs(q.x) - size * 0.052, abs(q.y - h.wall - h.roof * 0.30) - size * 0.070);
        if (gable_window < 0.0) { return vec4f(4.0, k, step(size * 0.008, abs(q.x)) , fract(h.seed.y * 7.7) * 0.8); }
        return vec4f(3.0, k, 0.72 + 0.14 * step(0.5, fract(q.x / size * 11.0)), 0.0);
      }
      if (abs(q.x) < h.half && q.y > 0.0 && q.y <= h.wall) {
        let n = select(2.0, 3.0, h.seed.y > 0.45);
        let c = floor((q.x / h.half * 0.5 + 0.5) * n);
        let wx = (fract((q.x / h.half * 0.5 + 0.5) * n) - 0.5) * 2.0 * h.half / n;
        let door = c == floor(h.seed.x * n);
        let wy = q.y - h.wall * 0.54;
        if (door && abs(wx) < size * 0.062 && q.y < h.wall * 0.72) { return vec4f(3.0, k, 0.42, 0.0); }
        if (!door && abs(wx) < size * 0.078 && abs(wy) < size * 0.094) {
          let bars = step(size * 0.010, abs(wx)) * step(size * 0.010, abs(wy - size * 0.02));
          return vec4f(4.0, k, bars, hash21(vec2f(c + f32(j) + base * 5.0, 800.0 + k * 9.0)));
        }
        let boards = 0.80 + 0.13 * step(0.5, fract(q.y / size * 13.0)) - 0.30 * smoothstep(size * 0.10, 0.0, h.wall - q.y);
        return vec4f(3.0, k, boards, 0.0);
      }
    }
    if (p.y < land) {
      let below = land - p.y;
      let drift = 0.5 + 0.5 * noise(vec2f(p.x / size * 0.8, p.y / size * 2.6));
      return vec4f(1.0, k, saturate1(0.95 - 0.50 * below / (size * 1.8) + 0.24 * (drift - 0.5)), 0.0);
    }
  }
  return vec4f(0.0);
}

fn awake() -> f32 {
  let h = select(hour(), hour() + 24.0, hour() < 12.0);
  let evening = smoothstep(15.5, 18.5, h) * (1.0 - 0.80 * smoothstep(21.5, 25.5, h));
  let morning = 0.34 * smoothstep(28.5, 30.0, h);
  return (0.92 * evening + morning) * (1.0 - smoothstep(31.0, 32.5, h)) + 0.0;
}

fn ridge(x: f32) -> f32 {
  return 0.40 + 0.26 * (1.0 - abs(noise(vec2f(x * 0.95 + 3.0, 2.0)))) - 0.10 + 0.06 * noise(vec2f(x * 3.4, 5.0)) + 0.022 * noise(vec2f(x * 9.0, 8.0));
}

fn back(p: vec2f) -> vec3f {
  let up = saturate1((p.y - 0.05) / 0.95);
  var colour = mix(tone(1), tone(0), smoothstep(0.0, 1.0, up));
  let place = vec2f(sun_x() * aspect() * 0.66, 0.36 + 0.52 * abs(sun_y()));
  let d = distance(p, place);
  colour = mix(colour, tone(2), 0.45 * exp(-d * 3.0));
  let radius = mix(0.050, 0.040, night());
  colour = mix(colour, mix(tone(2), vec3f(1.0), 0.6), 0.9 * smoothstep(radius + pixel() * 1.5, radius - pixel() * 1.5, d));
  if (night() > 0.0) { colour += mix(tone(2), vec3f(1.0), 0.5) * stars(p) * 0.8 * night() * smoothstep(0.2, 0.6, up); }
  /* A range far behind, white with the light of the hour on one side. */
  let top = ridge(p.x);
  if (p.y < top) {
    let n = noised(vec2f(p.x * 3.2 + p.y * 2.0, p.y * 3.0));
    let m = noised(vec2f(p.x * 9.0 + p.y * 5.0, p.y * 8.0));
    let side = saturate1(0.5 - 0.40 * sign(sun_x() + 0.001) * (n.y * 0.6 + m.y * 0.35));
    var hill = mix(tone(3), tone(2), side);
    hill = mix(hill, tone(1), 0.36 + 0.55 * smoothstep(0.0, 0.42, top - p.y));
    colour = mix(colour, hill, smoothstep(0.0, pixel() * 1.5, top - p.y));
  }
  return colour;
}

fn smoke(p: vec2f) -> f32 {
  let t = seconds();
  var sum = 0.0;
  for (var i = 2; i < ROWS; i++) {
    let k = f32(i) / f32(ROWS - 1);
    let size = scale_of(k);
    let base = floor(p.x / (size * 2.15));
    for (var j = -1; j <= 1; j++) {
      let h = house(base + f32(j), k);
      if (h.here < 0.5 || h.seed.y < 0.30) { continue; }
      let from_ = h.at + vec2f(h.half * 0.42 * sign(h.seed.x - 0.5), h.wall + h.roof * 0.98);
      let up = (p.y - from_.y) / size;
      if (up < 0.0 || up > 3.2) { continue; }
      let lean = size * (0.16 * up * up * 0.5 + 0.14 * up * noise(vec2f(up * 0.9 - t * 0.12, h.seed.x * 40.0)));
      let wide = size * (0.045 + 0.11 * up);
      let d = (p.x - from_.x - lean) / wide;
      let body = soft(vec2f(d * 0.9 + h.seed.y * 9.0, up * 2.2 - t * 0.35));
      sum = max(sum, exp(-d * d * 1.4) * smoothstep(3.2, 0.6, up) * smoothstep(0.0, 0.12, up) * (0.30 + 0.70 * body));
    }
  }
  return sum;
}

fn snow(p: vec2f) -> f32 {
  let t = seconds();
  var sum = 0.0;
  for (var i = 0; i < 4; i++) {
    let n = f32(i);
    let scale = 15.0 - 3.3 * n;
    let fall = t * (0.040 + 0.020 * n);
    let q = (p + vec2f(0.035 * sin(t * 0.13 + n * 2.0) + t * 0.006, fall)) * scale + n * 17.0;
    let c = floor(q);
    let r = hash22(c);
    let at = 0.5 + vec2f(0.30 * sin(t * (0.3 + 0.4 * r.x) + r.y * 6.3), 0.5 * (r.y - 0.5));
    let away = length(q - c - at) / scale;
    let size = (0.0024 + 0.0013 * n) * (0.7 + 0.6 * r.x);
    sum += smoothstep(size, size * 0.25, away) * step(0.42, r.x) * (0.45 + 0.14 * n);
  }
  return sum;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let layer = baked(uv);
  let kind = floor(layer.x + 0.5);
  let k = layer.y;
  let share = awake();
  var colour: vec3f;
  if (kind < 0.5) {
    colour = back(p);
  } else {
    let snowy = mix(tone(3), tone(2), layer.z);
    colour = snowy;
    if (kind > 2.5 && kind < 3.5) { colour = mix(tone(4), tone(1), 0.06) * layer.z; }
    if (kind > 3.5 && kind < 4.5) {
      let lit = smoothstep(share + 0.015, share - 0.015, layer.w * 0.95);
      let flicker = 0.94 + 0.06 * noise(vec2f(seconds() * 0.7, layer.w * 90.0));
      colour = mix(tone(4) * 0.55, mix(mix(tone(4), tone(0), 0.55) * 0.8, tone(5) * 1.05 * flicker, lit), 0.12 + 0.88 * layer.z);
    }
    if (kind > 4.5 && kind < 5.5) { colour = mix(mix(tone(4), tone(0), 0.42) * 0.62, snowy * 0.96, layer.z * 0.88); }
    if (kind > 5.5) { colour = tone(4) * 0.75; }
    colour = mix(colour, tone(1), (1.0 - k) * 0.46);
    /* The windows warm the snow under them. */
    if (kind < 2.5) {
      let size = scale_of(k);
      let base = floor(p.x / (size * 2.15));
      for (var j = -1; j <= 1; j++) {
        let h = house(base + f32(j), k);
        if (h.here < 0.5) { continue; }
        let d = (p - h.at - vec2f(0.0, -size * 0.18)) / vec2f(h.half * 1.5, size * 0.42);
        colour += tone(5) * 0.30 * share * (1.0 - day()) * exp(-dot(d, d)) * mix(0.55, 1.0, k);
      }
    }
  }
  colour = mix(colour, mix(tone(1), tone(2), 0.5), smoke(p) * mix(0.55, 0.40, night()));
  return colour + (mix(tone(2), vec3f(1.0), 0.35) - colour) * min(snow(p), 1.0) * mix(0.85, 0.75, night());
}
