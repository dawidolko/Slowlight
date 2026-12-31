/*
Viaduct: a stone bridge across a misty valley, and a train every few minutes.
Ridges, firs, arches and every course of stone are baked. A frame moves the mist
between them and runs the train, whose windows glow after dark.
Colours: 0 high sky, 1 mist and low sky, 2 far ridges, 3 near firs, 4 stone, 5 windows and lamps.
---
title = "Viaduct"
summary = "A train crossing a stone viaduct high above a valley full of mist."
bake = true
fps = 24

[[palette]]
id = "highland"
title = "Highland"
day = ["#7fa9cc", "#eef1ea", "#7f9fae", "#2f4f44", "#c9b79c", "#ffe2a0"]
dusk = ["#474a86", "#ffb58c", "#7d6386", "#2b2c40", "#b87f6c", "#ffc061"]
night = ["#060b1e", "#22335a", "#142142", "#050a14", "#33405e", "#ffb347"]

[[palette]]
id = "autumn-line"
title = "Autumn Line"
day = ["#a9bccb", "#f8ead2", "#c08f63", "#7a3f22", "#d8c3a4", "#ffe6a8"]
dusk = ["#5d3f6a", "#ff9d6b", "#9c4f4c", "#43202a", "#b86f58", "#ffcb70"]
night = ["#0d0817", "#3a2540", "#241630", "#0c0610", "#4a3646", "#ffa945"]

[[palette]]
id = "jade-gorge"
title = "Jade Gorge"
day = ["#8fc0bd", "#f0f5e6", "#6ea596", "#1f5148", "#bfc4ae", "#fff0b0"]
dusk = ["#25505f", "#f0c08e", "#4a7274", "#12302f", "#a08f78", "#ffd37a"]
night = ["#020e14", "#123c42", "#0a2529", "#020c0c", "#27464a", "#ffc65c"]
*/

const DECK: f32 = 0.075;
const PIER: f32 = 0.335;

fn valley(x: f32) -> f32 {
  let u = x / aspect() + 0.04;
  return -0.86 + 1.02 * pow(abs(u), 2.3) + 0.05 * noise(vec2f(x * 1.6, 3.0));
}

/* One fir: v runs from the foot to the top. */
fn fir(q: vec2f, tall: f32, seed: f32) -> f32 {
  let v = q.y / tall;
  if (v < -0.05 || v > 1.0) { return 0.0; }
  let tier = fract(v * 8.0 + seed * 3.0 + 0.25 * abs(q.x) / tall);
  let half = tall * (0.165 * pow(1.0 - max(v, 0.0), 0.85) * (1.0 - 0.45 * tier) + 0.004) * (0.9 + 0.25 * noise(vec2f(v * 23.0, seed * 60.0)));
  return smoothstep(pixel(), -pixel(), abs(q.x) - half);
}

/* A slope covered with firs. Returns cover and how much light the place catches. */
fn wood(p: vec2f, base: f32, size: f32, seed: f32, level: vec2f) -> vec2f {
  var out = vec2f(0.0);
  for (var layer = 0; layer < 3; layer++) {
    let n = f32(layer);
    let wide = size * 0.23;
    let id0 = floor(p.x / wide + n * 0.33);
    for (var j = -1; j <= 1; j++) {
      let id = id0 + f32(j);
      let r = hash22(vec2f(id, seed + n * 17.0));
      let x = (id + 0.5 - n * 0.33 + 0.7 * (r.x - 0.5)) * wide;
      let tall = size * (0.62 + 0.55 * r.y);
      let foot = base + level.x * (x - p.x) + level.y * noise(vec2f(x * 2.3, seed)) - n * size * 0.34 - 0.1 * size;
      let c = fir(vec2f(p.x - x, p.y - foot), tall, r.x);
      if (c > 0.0) { out = vec2f(max(out.x, c), mix(out.y, 0.35 + 0.5 * r.y + 0.35 * saturate1((p.y - foot) / tall) - 0.14 * n, c)); }
    }
  }
  return out;
}

fn far_ridge(x: f32, i: f32) -> f32 {
  return 0.40 - 0.17 * i + (0.17 - 0.03 * i) * noise(vec2f(x * (0.75 + 0.35 * i) + i * 9.0, 2.0)) + 0.045 * noise(vec2f(x * 3.1 + i * 5.0, 7.0)) + 0.012 * noise(vec2f(x * 11.0, 9.0 + i));
}

/* x: 0 sky, 1 to 3 ridges, 4 stone, 5 firs behind the bridge, 6 firs before it; y: light; z: height over the valley floor. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let side = sign(sun_x() + 0.001) * smoothstep(0.0, 0.25, abs(sun_x()));
  let floor_ = valley(p.x);
  let bank = -1.02 + 0.40 * pow(abs(p.x / aspect() + 0.12), 1.8);
  let front = wood(p, bank, 0.40, 40.0, vec2f(0.0, 0.07));
  if (front.x > 0.5) { return vec4f(6.0, front.y, p.y + 1.0, 0.0); }
  if (p.y < bank + 0.02 + 0.03 * noise(vec2f(p.x * 9.0, 1.0))) { return vec4f(6.0, 0.30, p.y + 1.0, 0.0); }

  let bay = floor(p.x / PIER);
  let u = p.x - (bay + 0.5) * PIER;
  let under = DECK - p.y;
  let half_pier = 0.030 + 0.012 * smoothstep(0.1, 0.9, under);
  let radius = PIER * 0.5 - 0.031;
  let spring = 0.062 + radius;
  let courses = p.y * 46.0;
  let row = floor(courses);
  let brick = hash22(vec2f(floor(p.x * 27.0 + 0.5 * (row - 2.0 * floor(row * 0.5))), row + 200.0));
  let joint = smoothstep(0.10, 0.0, fract(courses)) * 0.10;
  var rough = 0.92 + 0.15 * brick.x - joint + 0.10 * noise(p * vec2f(5.0, 3.0));
  if (under > -0.030 && under < spring + 0.02 || (under >= spring && under < 2.0)) {
    /* Parapet, the row of small stones under it, then arches and piers. */
    if (under < 0.0) { return vec4f(4.0, rough * 1.10, p.y + 1.0, 0.0); }
    if (under < 0.013) { return vec4f(4.0, 0.62 + 0.25 * step(0.45, fract(p.x * 42.0)), p.y + 1.0, 0.0); }
    let arch = length(vec2f(u, max(spring - under, 0.0)));
    let gap = select(PIER * 0.5 - half_pier - abs(u), radius - arch, under < spring);
    if (gap <= 0.0) {
      let ring = select(0.0, smoothstep(-0.020, -0.016, gap), under < spring);
      let lit = select(0.0, 0.12 * side * sign(-u) , under > spring);
      let stain = 0.10 * smoothstep(0.02, 0.10, under) * smoothstep(0.22, 0.10, under);
      return vec4f(4.0, rough + 0.12 * ring * step(0.25, fract(atan2(u, spring - under) * 7.0)) + lit - stain, p.y + 1.0, 0.0);
    }
    /* The inside of an arch, seen because the bridge is as deep as it is wide. */
    let look = clamp(p.x * 0.030, -0.045, 0.045);
    let u2 = u + look;
    let arch2 = length(vec2f(u2, max(spring - under + 0.014, 0.0)));
    let gap2 = select(PIER * 0.5 - half_pier - abs(u2), radius - arch2, under < spring + 0.014);
    if (gap2 <= 0.0) { return vec4f(4.0, (0.46 + 0.14 * side * sign(look)) * (0.9 + 0.12 * brick.x - joint), p.y + 1.0, 0.0); }
  }
  let behind_ = wood(p, floor_ + 0.10, 0.17, 80.0, vec2f(0.0, 0.05));
  if (behind_.x > 0.5) { return vec4f(5.0, behind_.y, p.y + 1.0, 0.0); }
  if (p.y < floor_ + 0.08) { return vec4f(5.0, 0.35, p.y + 1.0, 0.0); }
  for (var i = 2; i >= 0; i--) {
    let top = far_ridge(p.x, f32(i));
    if (p.y < top) {
      let n = noised(vec2f(p.x * 4.0 + p.y * 3.0, p.y * 5.0 + f32(i) * 9.0));
      return vec4f(1.0 + f32(i), saturate1(0.55 - 0.30 * side * n.y * 0.5 + 0.12 * noise(p * 26.0)), top - p.y, 0.0);
    }
  }
  return vec4f(0.0);
}

fn sun_at() -> vec2f { return vec2f(sun_x() * aspect() * 0.66, 0.12 + 0.76 * abs(sun_y())); }

fn sky(p: vec2f) -> vec3f {
  let up = saturate1(p.y * 0.95);
  var colour = mix(tone(1), tone(0), smoothstep(0.0, 1.0, pow(up, 0.8)));
  let disc = mix(vec3f(1.0, 0.97, 0.90), vec3f(0.84, 0.89, 1.0), night());
  let d = distance(p, sun_at());
  colour = mix(colour, disc, 0.40 * exp(-d * 3.0) * mix(1.0, 0.45, night()));
  let thin = smoothstep(0.50, 0.85, soft_fbm(vec2f(p.x * 0.7 - seconds() * 0.002, p.y * 4.0 + p.x * 0.4), 3));
  colour = mix(colour, mix(tone(1), disc, 0.3), 0.40 * thin * mix(1.0, 0.35, night()));
  if (night() > 0.0) { colour += disc * stars(p) * night() * smoothstep(0.1, 0.6, up) * (1.0 - thin); }
  return mix(colour, disc, smoothstep(0.047 + pixel(), 0.047 - pixel(), d));
}

const CAR: f32 = 0.262;

/* The train: x cover, y window, z light on the body, w roof and wheels. */
fn train(p: vec2f, head: f32, way: f32) -> vec4f {
  let x = (head - p.x) * way;
  let y = p.y - DECK - 0.030;
  let all = CAR * 5.0;
  if (x < 0.0 || x > all || y < -0.012 || y > 0.075) { return vec4f(0.0); }
  let car = floor(x / CAR);
  let u = x - car * CAR;
  let e = pixel();
  let nose = select(0.0, 0.055 * pow(saturate1((y - 0.010) / 0.052), 1.6), car < 0.5);
  let tail = select(0.0, 0.055 * pow(saturate1((y - 0.010) / 0.052), 1.6), car > 3.5);
  let along = min(u - 0.004 - nose, CAR - 0.004 - tail - u);
  let body = min(min(along, y - 0.004), 0.060 - y);
  let cover = smoothstep(-e, e, body);
  let bay = fract((u - 0.012) / 0.0305);
  let glass = max(abs(bay - 0.5) - 0.34, (abs(y - 0.036) - 0.0105) / 0.0305);
  let inside = step(0.024, u) * step(u, CAR - 0.026);
  let window = smoothstep(e * 20.0, -e * 20.0, glass) * inside;
  let joint = step(0.5, saturate1(1.0 - abs(u - CAR * 0.5) / (CAR * 0.5 + 0.002)) * 1.0);
  let low = smoothstep(e, -e, max(abs(y - 0.0) - 0.006, 0.018 - min(u, CAR - u))) * 0.9;
  return vec4f(max(cover, low * (0.7 + 0.3 * joint)), window * cover, saturate1(y / 0.06), max(smoothstep(0.052, 0.056, y), smoothstep(0.010, 0.006, y)));
}

fn mist(p: vec2f, height: f32, thick: f32, speed: f32, seed: f32) -> f32 {
  let t = seconds();
  let a = soft_fbm(vec2f(p.x * 0.85 + t * speed + seed, p.y * 2.6 - t * speed * 0.25 + seed * 3.0), 4);
  let line = height + 0.30 * (a - 0.5);
  return smoothstep(line + thick, line - thick, p.y) * (0.55 + 0.75 * a);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let b = baked(uv);
  let kind = floor(b.x + 0.5);
  let dark = 1.0 - day();
  var colour: vec3f;
  if (kind < 0.5) { colour = sky(p); }
  else if (kind < 3.5) {
    let near = (kind - 1.0) * 0.5;
    colour = mix(tone(2), tone(3), 0.42 * near) * (0.62 + 0.70 * b.y);
    colour = mix(colour, tone(1), mix(0.62, 0.24, near) + 0.34 * smoothstep(0.02, 0.36, b.z));
  } else if (kind > 4.5 && kind < 5.5) {
    colour = mix(tone(3) * (0.55 + 0.75 * b.y), tone(1), 0.26);
  } else { colour = tone(1); }

  if (kind < 4.5 || kind < 5.5) {
    let back = mist(p, -0.20, 0.34, 0.010, 3.0);
    colour = mix(colour, mix(tone(1), tone(2), 0.10), saturate1(back) * 0.80);
  }
  if (kind > 3.5 && kind < 4.5) {
    let away = exp(-pow((p.x - sun_at().x) * 0.7, 2.0));
    colour = tone(4) * b.y * mix(0.80, 0.98, away);
    colour = mix(colour, tone(1), 0.05 + 0.24 * smoothstep(0.75, 0.0, b.z));
  }

  /* A train every three minutes, now from one side and now from the other. */
  let every = 170.0;
  let trip = floor(t / every + 0.94);
  let f = (t / every + 0.94 - trip) * every;
  let r = hash22(vec2f(trip, 71.0));
  let way = select(-1.0, 1.0, r.x < 0.5);
  let head = way * (-aspect() - 0.05 + f * 0.062);
  if (p.y > DECK - 0.10 && p.y < DECK + 0.14) {
    let c = train(p, head, way);
    if (kind < 5.5) {
      var metal = mix(tone(4), tone(3), 0.62) * (0.70 + 0.55 * c.z);
      if (p.y - DECK - 0.030 < 0.022) { metal = mix(metal, tone(5), 0.42 * mix(1.0, 0.35, dark)); }
      metal = mix(metal, tone(3) * 0.55, c.w * 0.75);
      let glass = mix(mix(tone(0), tone(1), 0.45) * 0.62, tone(5) * 1.02, smoothstep(0.15, 0.75, dark));
      metal = mix(metal, glass, c.y);
      if (p.y > DECK + 0.028) { colour = mix(colour, metal, c.x); }
      let x = (head - p.x) * way;
      let on = smoothstep(-0.02, 0.05, x) * smoothstep(CAR * 5.0 + 0.02, CAR * 5.0 - 0.05, x);
      let spill = exp(-abs(p.y - DECK - 0.02) * 30.0) * on * step(p.y, DECK + 0.03);
      colour += tone(5) * spill * dark * 0.20;
      let front = -x;
      let beam = smoothstep(0.0, 0.01, front) * exp(-front * 6.0) * exp(-pow((p.y - DECK - 0.046) / (0.010 + 0.10 * max(front, 0.0)), 2.0));
      let spot = exp(-dot(vec2f(front, p.y - DECK - 0.046), vec2f(front, p.y - DECK - 0.046)) * 5200.0);
      colour += mix(tone(5), vec3f(1.0), 0.4) * (beam * 0.42 + spot * 0.9) * (0.10 + 0.90 * dark) * step(DECK + 0.004, p.y);
    }
  }

  let low = mist(p, -0.60, 0.30, -0.016, 11.0);
  if (kind < 5.5) { colour = mix(colour, tone(1), saturate1(low) * 0.88); }
  if (kind > 5.5) {
    colour = tone(3) * (0.34 + 0.60 * b.y);
    colour = mix(colour, tone(1), 0.05 + 0.10 * saturate1(mist(p, -0.72, 0.3, 0.02, 21.0)));
  }
  return colour;
}
