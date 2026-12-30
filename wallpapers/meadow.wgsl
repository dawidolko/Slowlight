/*
Meadow: wind walking over long grass.
Rows of blades are drawn from the front to the back and a pixel stops as soon as
it is covered. One gust field bends all rows, so waves cross the whole field.
Colours: 0 high sky, 1 horizon, 2 lit blade tips, 3 roots, 4 sun, 5 flowers by day and fireflies by night.
---
title = "Meadow"
summary = "Gusts crossing long grass, seed heads by day and fireflies after dark."
bake = false
fps = 30

[[palette]]
id = "june"
title = "June"
day = ["#7fb0cf", "#e9efdf", "#bcc65a", "#234225", "#fffbe0", "#f6f1dc"]
dusk = ["#54618a", "#f4b27c", "#dca24a", "#2a2a26", "#ffd58e", "#ffe2b0"]
night = ["#070d1a", "#1a2c3c", "#3e5c52", "#050b0c", "#cfdcec", "#d9f06a"]

[[palette]]
id = "barley"
title = "Barley"
day = ["#8fb4c6", "#f3ead2", "#e2bf72", "#6e4a22", "#fff6da", "#c4452f"]
dusk = ["#6a5475", "#f29d72", "#e48f4a", "#3d2018", "#ffcb8a", "#d8432c"]
night = ["#0a0b16", "#2a2733", "#5f5346", "#0c0809", "#e2d9cf", "#ffc65a"]

[[palette]]
id = "heather"
title = "Heather"
day = ["#93a9bd", "#e6e2e2", "#a6a97c", "#3a3a35", "#ffffff", "#a5588c"]
dusk = ["#4b4a72", "#dd9a94", "#a98672", "#2a2230", "#ffd2b4", "#c05f98"]
night = ["#080a15", "#20243a", "#434a55", "#07080c", "#d3d8ea", "#b4a0ff"]
*/

fn uneven(x: f32) -> f32 {
  let i = floor(x);
  let f = x - i;
  return mix(hash11(i), hash11(i + 1.0), f * f * (3.0 - 2.0 * f));
}

fn gust(x: f32, depth: f32) -> f32 {
  let t = seconds();
  let front = noise(vec2f(x * 0.55 - t * 0.20, depth * 0.55 + t * 0.013));
  let small = noise(vec2f(x * 1.7 - t * 0.42, depth * 1.3 + 7.0));
  return smoothstep(-0.55, 0.75, front) * 0.95 + small * 0.28;
}

fn backdrop(p: vec2f) -> vec3f {
  let up = saturate1((p.y + 0.05) / 1.05);
  var colour = mix(tone(1), tone(0), 1.0 - exp(-up * 2.2));
  let place = vec2f(sun_x() * aspect() * 0.62, -0.02 + abs(sun_y()) * 1.25);
  let d = distance(p, place);
  let low = 1.0 - smoothstep(0.15, 0.9, abs(sun_y()));
  colour += tone(4) * (0.42 * exp(-d * 3.4) + 0.16 * exp(-d * 1.2)) * (0.25 + 0.75 * low) * (1.0 - 0.7 * night());
  colour = mix(colour, tone(4) * 1.1, smoothstep(0.060, 0.052, d));
  let cloud = smoothstep(0.50, 0.84, soft_fbm(vec2f(p.x * 0.75 - seconds() * 0.004, p.y * 2.9) + 6.0, 5)) * smoothstep(0.0, 0.35, up);
  colour = mix(colour, mix(tone(1), tone(4), 0.5), cloud * 0.55 * (1.0 - night()));
  if (night() > 0.0) {
    colour += vec3f(0.85, 0.9, 1.0) * stars(p) * night() * smoothstep(0.0, 0.4, up);
  }
  for (var i = 0; i < 3; i++) {
    let k = f32(i);
    let line_ = 0.13 - k * 0.055 + 0.10 * noise(vec2f(p.x * (0.6 + 0.35 * k), 30.0 + k * 7.0)) + 0.012 * noise(vec2f(p.x * 9.0, k));
    let hill = mix(mix(tone(3), tone(2), 0.35), tone(1), 0.80 - 0.20 * k);
    colour = mix(colour, hill, smoothstep(pixel(), -pixel(), p.y - line_));
  }
  return colour;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let rows = 13;
  var colour = vec3f(0.0);
  var open = 1.0;
  let sun_place = sun_x() * aspect() * 0.62;
  let through = exp(-abs(p.x - sun_place) * 1.0) * (1.0 - 0.6 * night());
  let back = pow(saturate1((p.y + 1.62) / 1.56), 1.613);
  let push = gust(p.x, back * 5.0);
  for (var i = 0; i < rows; i++) {
    if (p.y > 0.45 || open < 0.02) { break; }
    let k = f32(i) / f32(rows - 1);
    let foot = mix(-1.62, -0.06, pow(k, 0.62)) + 0.022 * sin(p.x * 1.3 + k * 23.0) + 0.012 * sin(p.x * 3.7 + k * 51.0);
    let clump = uneven(p.x * mix(1.6, 6.0, k) + k * 230.0);
    let tall = mix(1.02, 0.085, pow(k, 0.55)) * (0.66 + 0.62 * clump);
    let haze = k * k * 0.60;
    if (p.y < foot) {
      let root = mix(tone(3), tone(2), smoothstep(0.0, 0.95, back * 0.40 + 0.14) * (0.50 + 0.38 * push)) * 0.93;
      colour += open * mix(root * mix(0.34, 1.0, smoothstep(0.0, 0.60, back * 0.55 + 0.06)), tone(1), back * back * 0.60);
      open = 0.0;
      break;
    }
    if (p.y > foot + tall * 1.22) { continue; }
    let wide = mix(0.060, 0.0080, pow(k, 0.50));
    let x = p.x + hash11(f32(i) * 3.0 + 1.0) * 20.0;
    let c = floor(x / wide);
    for (var j = -2; j <= 2; j++) {
      let id = c + f32(j);
      let r = hash22(vec2f(id, f32(i) * 17.0));
      let s = fract(r * vec2f(61.7, 93.1));
      let height = tall * (0.45 + 0.75 * r.x);
      let v = (p.y - foot) / height;
      if (v < 0.0 || v > 1.0) { continue; }
      let sway = 0.16 * sin(seconds() * (0.9 + r.x) + r.y * TAU);
      let lean = ((r.y - 0.5) * 2.4 + push * 1.5 - 0.5 + sway) * wide;
      let middle = (id + 0.5 + (s.x - 0.5) * 0.9) * wide + lean * v * v * (0.55 + 0.75 * v);
      let flower = s.y > 0.94 && i > 0 && i < 11;
      var half = wide * (0.17 + 0.20 * s.x) * pow(1.0 - v, 0.75) * smoothstep(-0.30, 0.35, v) + pixel() * 0.30;
      if (flower) { half = wide * 0.055 + pixel() * 0.35; }
      let d = abs(x - middle);
      var cover = smoothstep(half + pixel() * 0.6, half - pixel() * 0.6, d);
      let sheen = smoothstep(0.35, 1.15, push);
      var blade = mix(tone(3), tone(2), saturate1(smoothstep(0.0, 0.95, v + k * 0.40) * (0.50 + 0.38 * push)));
      blade *= 0.62 + 0.62 * s.x;
      blade = mix(blade, mix(tone(2), tone(4), 0.42), sheen * v * v * 0.42 * (1.0 - 0.55 * night()));
      let side = (x - middle) / max(half, 0.0001);
      blade *= 1.0 + 0.22 * side * sun_x();
      blade += mix(tone(2), tone(4), 0.35) * v * v * through * (0.12 + 0.36 * dusk()) * (0.4 + 0.8 * push);
      if (flower) {
        let head = distance(vec2f(x, p.y * 0.72), vec2f(middle, (foot + height * 0.95) * 0.72));
        let petal = smoothstep(wide * 0.20 + pixel(), wide * 0.20 - pixel(), head);
        blade = mix(blade, tone(5) * (0.75 + 0.3 * push) * mix(1.0, 0.30, night()), petal);
        cover = max(cover, petal);
      }
      let sunk = mix(0.34, 1.0, smoothstep(0.0, 0.60, v + k * 0.55));
      colour += open * cover * mix(blade * sunk, tone(1), haze);
      open *= 1.0 - cover;
    }
  }
  if (open > 0.01) {
    colour += open * backdrop(p);
  }
  for (var i = 0; i < 18; i++) {
    let r = hash22(vec2f(f32(i), 900.0));
    let s = hash22(vec2f(f32(i), 901.0));
    let t = seconds() * 0.11;
    let wander = vec2f(sin(t * (0.7 + s.x) + r.x * 50.0), sin(t * (1.1 + s.y) + r.y * 50.0)) * 0.5;
    let drift = fract(r.x + seconds() * 0.004 * (0.5 + s.x)) * 2.4 - 1.2;
    let at = vec2f(mix((r.x * 2.0 - 1.0), drift, 1.0 - night()) * aspect(), -0.62 + 0.95 * r.y) + wander * 0.30;
    let d = distance(p, at);
    let blink = pow(0.5 + 0.5 * sin(seconds() * (0.5 + 0.5 * s.x) + s.y * TAU), 3.0);
    let size = point_size() * (1.0 + 1.3 * s.x);
    colour += tone(5) * night() * blink * (exp(-d * d / (size * size)) + 0.10 * exp(-d * 34.0));
    colour = mix(colour, tone(4), (1.0 - night()) * 0.65 * exp(-d * d / (size * size * 0.8)));
  }
  return colour;
}
