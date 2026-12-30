/*
Beacon: a lighthouse on a headland above a slow sea.
The headland is baked. Each frame moves the swell and turns the lamp, whose beam
is seen from the side and grows short and bright when it points at you.
Colours: 0 high sky, 1 horizon, 2 far water, 3 near water, 4 land, 5 sun, moon and lamp.
---
title = "Beacon"
summary = "A lighthouse turning its beam through the sea mist after dark."
bake = true
fps = 24

[[palette]]
id = "atlantic-coast"
title = "Atlantic Coast"
day = ["#7fb0cf", "#e9eeea", "#7fa9b8", "#1f5a73", "#56664a", "#fffbe8"]
dusk = ["#46507f", "#f4a98a", "#a5788a", "#2a3355", "#2b2836", "#ffd9a0"]
night = ["#040a18", "#17304a", "#12283e", "#050d1a", "#04070c", "#ffe9bd"]

[[palette]]
id = "copper-evening"
title = "Copper Evening"
day = ["#a9bfc4", "#f7ead6", "#c2b29a", "#5d6f70", "#6f5e40", "#fffaea"]
dusk = ["#6d4358", "#ff9c5e", "#b9604f", "#43243a", "#2c1822", "#ffd08a"]
night = ["#0d0810", "#3b2230", "#2a1824", "#0b060c", "#070408", "#ffd39c"]

[[palette]]
id = "northern"
title = "Northern"
day = ["#9cc0c8", "#eef4f2", "#94b8b8", "#355f68", "#6a7466", "#ffffff"]
dusk = ["#33566e", "#d9c1b4", "#6f8a92", "#1c3646", "#1d2a30", "#ffe6c4"]
night = ["#020d12", "#0f3a42", "#0b2b33", "#03111a", "#02080b", "#d9fff0"]
*/

const SEA: f32 = -0.20;

fn lamp_at() -> vec2f { return vec2f(aspect() * 0.50, 0.285); }

fn cliff(x: f32) -> f32 {
  let from_edge = x - aspect() * 0.24;
  let stack = x - aspect() * 0.145;
  if (from_edge < -0.03) {
    let tall = 0.165 * pow(saturate1(1.0 - abs(stack + 0.010) / 0.060), 0.45) * (0.80 + 0.35 * noise(vec2f(x * 26.0, 1.0))) + 0.075 * pow(saturate1(1.0 - abs(stack - 0.095) / 0.040), 0.6);
    return SEA - 0.13 + tall + 0.012 * noise(vec2f(x * 40.0, 5.0));
  }
  let rise = 0.30 * smoothstep(-0.02, 0.10, from_edge) + 0.07 * smoothstep(0.08, 0.55, from_edge) - 0.05 * smoothstep(0.55, 1.1, from_edge);
  return SEA - 0.10 + rise + 0.018 * noise(vec2f(x * 7.0, 3.0)) + 0.008 * noise(vec2f(x * 23.0, 9.0));
}

fn box(p: vec2f, half: vec2f) -> f32 {
  let d = abs(p) - half;
  return max(d.x, d.y);
}

/* x: 0 none, 1 land, 2 rock, 3 white wall, 4 red band, 5 dark metal, 6 window; y: shade; z: cover. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let e = pixel() * 0.7;
  let lamp = lamp_at();
  let foot = cliff(lamp.x) - 0.01;
  let v = (p.y - foot) / (lamp.y - 0.035 - foot);
  let half = mix(0.047, 0.030, saturate1(v));
  let x = p.x - lamp.x;
  let round_ = clamp(x / half, -1.0, 1.0);
  let wall = max(abs(x) - half, max(foot - p.y, p.y - lamp.y + 0.035));
  let gallery = box(p - vec2f(lamp.x, lamp.y - 0.033), vec2f(0.044, 0.0055));
  let rails = max(box(p - vec2f(lamp.x, lamp.y - 0.014), vec2f(0.042, 0.016)), 0.0016 - abs(fract(x / 0.0105) - 0.5) * 0.0105 + 0.0030);
  let frame_ = max(box(p - vec2f(lamp.x, lamp.y), vec2f(0.023, 0.030)), -box(p - vec2f(lamp.x, lamp.y), vec2f(0.0205, 0.026)));
  let roof = max(abs(x) - 0.030 * (1.0 - (p.y - lamp.y - 0.030) / 0.034), max(lamp.y + 0.029 - p.y, p.y - lamp.y - 0.064));
  let ball = min(distance(p, vec2f(lamp.x, lamp.y + 0.068)) - 0.0055, box(p - vec2f(lamp.x, lamp.y + 0.085), vec2f(0.0012, 0.018)));
  let metal = min(min(gallery, rails), min(frame_, min(roof, ball)));
  if (metal < e) { return vec4f(5.0, 0.5 - 0.5 * round_, smoothstep(e, -e, metal), 0.0); }
  if (wall < e) {
    let door = box(p - vec2f(lamp.x - 0.004, foot + 0.028), vec2f(0.0085, 0.020));
    let slit = min(box(p - vec2f(lamp.x - 0.004, mix(foot, lamp.y, 0.42)), vec2f(0.0042, 0.009)), box(p - vec2f(lamp.x - 0.004, mix(foot, lamp.y, 0.70)), vec2f(0.0038, 0.008)));
    if (slit < 0.0) { return vec4f(6.0, 0.4, 1.0, 0.0); }
    if (door < 0.0) { return vec4f(5.0, 0.6, 1.0, 0.0); }
    let band = step(0.5, fract(v * 2.0 + 0.24));
    return vec4f(3.0 + band, 0.5 - 0.5 * round_, smoothstep(e, -e, wall), 0.0);
  }
  /* The keeper's house beside the tower. */
  let h = p - vec2f(lamp.x + 0.175, cliff(lamp.x + 0.175) + 0.030);
  let house = box(h, vec2f(0.072, 0.036));
  let gable = max(abs(h.x) * 0.52 + (h.y - 0.036) - 0.046, 0.034 - h.y);
  let chimney = box(h - vec2f(0.045, 0.066), vec2f(0.008, 0.020));
  if (min(gable, chimney) < 0.0) { return vec4f(4.0, 0.75, 1.0, 0.0); }
  if (house < 0.0) {
    let pane = min(box(h - vec2f(-0.036, 0.004), vec2f(0.009, 0.011)), box(h - vec2f(0.034, 0.004), vec2f(0.009, 0.011)));
    if (pane < 0.0) { return vec4f(6.0, 0.0, 1.0, 0.0); }
    return vec4f(3.0, 0.45, 1.0, 0.0);
  }
  let top = cliff(p.x);
  if (p.y < top + e) {
    let below = top - p.y;
    let grass = smoothstep(0.045, 0.012, below + 0.02 * noise(p * 18.0));
    let rock = 0.5 + 0.5 * fbm(vec2f(p.x * 15.0 + p.y * 5.0, p.y * 5.0 - p.x * 4.0), 4) + 0.25 * noise(vec2f(p.x * 46.0, p.y * 9.0));
    return vec4f(select(2.0, 1.0, grass > 0.5), saturate1(mix(rock, 0.55 + 0.35 * noise(p * vec2f(60.0, 25.0)), grass)), smoothstep(e, -e, p.y - top), below);
  }
  return vec4f(0.0);
}

fn sun_place() -> vec2f { return vec2f(sun_x() * aspect() * 0.78, SEA + 0.05 + 0.86 * abs(sun_y())); }

fn sky(p: vec2f, mirrored: bool) -> vec3f {
  let up = saturate1((p.y - SEA) / 1.2);
  var colour = mix(tone(1), tone(0), 1.0 - exp(-up * 2.3));
  let d = distance(p, sun_place());
  colour = mix(colour, tone(5), 0.5 * exp(-d * 2.7) * (1.0 - 0.8 * night()));
  let radius = mix(0.055, 0.038, night());
  if (!mirrored) { colour = mix(colour, tone(5), smoothstep(radius + pixel(), radius - pixel(), d) * 0.95); }
  let q = vec2f(p.x * 0.75 - seconds() * 0.0028, p.y * 2.7 + 0.25 * p.x);
  let cloud = smoothstep(0.46, 0.82, soft_fbm(q + 1.7, 5)) * smoothstep(0.03, 0.28, up);
  colour = mix(colour, mix(tone(1), tone(5), 0.5), cloud * mix(0.62, 0.05, night()));
  if (night() > 0.0 && !mirrored) { colour += tone(5) * stars(p) * night() * smoothstep(0.08, 0.5, up) * (1.0 - 0.8 * cloud); }
  return colour;
}

/* The beam in x, the flare around the lamp in y. */
fn beam(p: vec2f) -> vec2f {
  let turn_ = seconds() * TAU / 26.0;
  let d = p - lamp_at();
  var sum = 0.0;
  for (var i = 0; i < 2; i++) {
    let a = turn_ + f32(i) * TAU * 0.5;
    let along = cos(a);
    let toward = sin(a);
    let ahead = d.x * sign(along);
    let long = max(abs(along), 0.08);
    let width = 0.012 + ahead * mix(0.055, 0.20, saturate1(toward)) / long * 0.6;
    let y = d.y - d.x * 0.03 + ahead * 0.03 * toward;
    let core = exp(-y * y / (width * width)) * step(0.0, ahead);
    sum += core * exp(-ahead * mix(2.3, 0.75, long)) * smoothstep(0.0, 0.03, ahead) * (0.55 + 0.45 * toward) * (0.35 + 0.65 * long) * 0.020 / (0.012 + width * 0.30);
  }
  let facing = pow(abs(sin(turn_)), 12.0);
  let r = length(d);
  return vec2f(sum, (0.35 + 0.65 * facing) * (exp(-r * 42.0) * 1.6 + 0.16 * exp(-r * 7.0) * facing));
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let layer = baked(uv);
  let kind = floor(layer.x + 0.5);
  let on = 1.0 - smoothstep(0.0, 0.55, day());
  var colour: vec3f;
  var shore = 0.0;
  if (p.y > SEA) {
    colour = sky(p, false);
  } else {
    let deep = SEA - p.y;
    let far = 0.16 / (deep + 0.018);
    let q = vec2f(p.x * far * 1.5, far * 3.2);
    let swell = noised(vec2f(q.x * 0.55 + t * 0.03, q.y * 1.4 + t * 0.20));
    let chop = noise(vec2f(q.x * 3.4 - t * 0.16, q.y * 5.0 + t * 0.42));
    let fine = noise(vec2f(q.x * 9.0 + t * 0.22, q.y * 15.0 + t * 0.8)) * smoothstep(1.6, 0.3, far);
    let tilt = swell.z * 0.42 + chop * 0.36 * smoothstep(9.0, 1.0, far) + 0.20 * fine;
    let mirror = sky(vec2f(p.x + swell.y * 0.03, SEA + 0.05 + deep * 0.9 + 0.22 * abs(tilt)), true);
    let body = mix(tone(2), tone(3), saturate1(deep * 1.7 + 0.25 * tilt));
    colour = mix(body, mirror, saturate1(0.46 - 0.42 * tilt - 0.20 * deep));
    let s = sun_place();
    let path = exp(-pow((p.x - s.x) / (0.07 + 0.42 * deep), 2.0)) * smoothstep(0.12, 0.75, tilt + 0.32);
    colour += tone(5) * path * mix(0.42, 0.26, night()) * (1.0 - 0.6 * smoothstep(0.4, 1.0, sun_y()));
    let lift = beam(vec2f(p.x, lamp_at().y - deep * 0.10));
    colour += tone(5) * lift.x * 0.24 * on * smoothstep(0.0, 0.7, tilt + 0.45);
    shore = smoothstep(0.05, 0.0, abs(p.y - (SEA - 0.095 + 0.012 * sin(t * 0.35 + p.x * 6.0)) - 0.016 * noise(vec2f(p.x * 16.0, t * 0.12)))) * max(smoothstep(aspect() * 0.20, aspect() * 0.27, p.x), smoothstep(0.13, 0.05, abs(p.x - aspect() * 0.145 - 0.03)));
    colour = mix(colour, mix(tone(1), tone(5), 0.3), shore * 0.55 * smoothstep(0.35, 0.65, soft(vec2f(p.x * 34.0, p.y * 60.0 - t * 0.3))) * mix(1.0, 0.35, night()));
  }
  if (kind > 0.5 && !(kind < 2.5 && p.y < SEA - 0.095 + 0.012 * sin(t * 0.35 + p.x * 6.0) + 0.016 * noise(vec2f(p.x * 16.0, t * 0.12)))) {
    let lit = saturate1(0.5 - 0.5 * sun_x() * (layer.y * 2.0 - 1.0));
    let ambient = mix(tone(1), tone(0), 0.45);
    var land = tone(4) * (0.62 + 0.75 * layer.y);
    if (kind > 1.5 && kind < 2.5) { land = mix(tone(4), tone(2), 0.35) * (0.38 + 0.85 * layer.y) * mix(1.0, 0.55, saturate1(layer.w * 3.0)); }
    let paint_ = mix(ambient, tone(5), 0.42 * (1.0 - night())) * mix(0.42, 1.0, lit) * mix(1.0, 0.62, night());
    if (kind > 2.5 && kind < 3.5) { land = paint_; }
    if (kind > 3.5 && kind < 4.5) { land = paint_ * vec3f(0.72, 0.10, 0.07); }
    if (kind > 4.5 && kind < 5.5) { land = mix(tone(4) * 0.5, ambient, 0.12); }
    if (kind > 5.5) { land = mix(tone(3) * 0.8, tone(5) * vec3f(1.0, 0.72, 0.36), on * step(layer.y, 0.2) * select(1.0, 0.12, hour() < 5.5 && hour() > 0.5) + on * 0.55 * step(0.2, layer.y)); }
    colour = mix(colour, land, layer.z);
  }
  let light = beam(p);
  let mist = 0.62 + 0.55 * soft_fbm(vec2f(p.x * 1.5 - t * 0.022, p.y * 3.4 + 2.0), 3);
  colour += tone(5) * on * (light.x * mist * 0.85 * select(1.0, 0.0, kind > 0.5) + light.y);
  let haze = exp(-abs(p.y - SEA) * 11.0) * 0.30 * select(1.0, 0.35, kind > 0.5);
  return mix(colour, tone(1), haze);
}
