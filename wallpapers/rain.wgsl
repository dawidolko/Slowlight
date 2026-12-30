/*
Rain: a wet window above a street, out of focus.
The street is only discs of light. The glass is misted; a drop wipes the mist
away and works as a small lens that shows the street upside down.
Colours: 0 sky, 1 street glow, 2 lamps, 3 tail lights, 4 cold lights, 5 mist on the glass.
---
title = "Rain"
summary = "Drops running down a misted window, each one holding the street upside down."
bake = false
fps = 30

[[palette]]
id = "city"
title = "City"
day = ["#8d9aa3", "#b9b9b1", "#ffd9a0", "#d9705c", "#dfe9ee", "#c4ccd0"]
dusk = ["#3a4660", "#a8736a", "#ffb765", "#e2503f", "#b9d0e6", "#6d6f84"]
night = ["#0c1322", "#4a2f33", "#ffa040", "#f0392f", "#8fc4e8", "#262c3b"]

[[palette]]
id = "harbour"
title = "Harbour"
day = ["#7f979c", "#a9bab6", "#f3e6b4", "#6fae9d", "#e4eff0", "#b9c8c8"]
dusk = ["#2e4a56", "#77807c", "#ffcf7a", "#3fa08d", "#b4dbe0", "#587074"]
night = ["#081a21", "#1f4042", "#ffc25a", "#1fb597", "#7fd4e6", "#182b30"]

[[palette]]
id = "neon-arcade"
title = "Arcade"
day = ["#98959f", "#c0b3b4", "#ffd0b0", "#d56a96", "#cfe6e2", "#c9c5cc"]
dusk = ["#43375a", "#a5617a", "#ffa56b", "#e23f7c", "#8fd8cc", "#74657f"]
night = ["#120d1e", "#4a2140", "#ff8a4c", "#ff2f78", "#4fe0c4", "#2a2233"]
*/

fn discs(p: vec2f, scale: f32, radius: f32, blur: f32, salt: f32, top: f32) -> vec3f {
  let g = p * scale;
  let c = floor(g);
  var sum = vec3f(0.0);
  for (var y = -1; y <= 1; y++) {
    for (var x = -1; x <= 1; x++) {
      let id = c + vec2f(f32(x), f32(y));
      let r = hash22(id + salt);
      let s = hash22(id + salt + 57.0);
      let height = (id.y + 0.5) / scale;
      if (s.x > 0.50 || height > top) { continue; }
      let d = distance(g, id + 0.15 + 0.7 * r) / scale;
      let size = radius * (0.55 + 0.75 * s.y);
      let soft_edge = blur + 0.006;
      let disc = smoothstep(size + soft_edge, size - soft_edge, d) * (0.70 + 0.45 * smoothstep(size * 0.45, size, d) * smoothstep(0.04, 0.0, blur));
      let pick = fract(s.x * 17.0);
      let hue = select(select(tone(4), tone(3), pick < 0.52), tone(2), pick < 0.34 || pick > 0.82);
      let flicker = 0.85 + 0.15 * sin(seconds() * (0.3 + s.y) + r.x * TAU);
      sum += hue * disc * flicker * (0.35 + 0.65 * r.y);
    }
  }
  return sum;
}

fn traffic(p: vec2f, row: f32, speed: f32, hue: vec3f, blur: f32) -> vec3f {
  let x = p.x * 1.9 - seconds() * speed;
  let c = floor(x);
  var sum = vec3f(0.0);
  for (var i = -1; i <= 1; i++) {
    let id = c + f32(i);
    let r = hash22(vec2f(id, row * 31.0));
    if (r.x > 0.55) { continue; }
    let where_ = (id + 0.3 + 0.4 * r.y) / 1.9;
    for (var k = 0; k < 2; k++) {
      let d = distance(vec2f(x / 1.9, p.y), vec2f(where_ + f32(k) * 0.085, row + 0.02 * r.y));
      let size = 0.050;
      sum += hue * smoothstep(size + blur + 0.006, size - blur - 0.006, d) * 0.62;
    }
  }
  return sum;
}

fn street(p: vec2f, blur: f32) -> vec3f {
  let lift = smoothstep(0.75, -0.85, p.y);
  var colour = mix(tone(0), tone(1), lift * lift);
  let towers = 0.10 + 0.36 * hash11(floor(p.x * 2.3 + 4.0)) + 0.16 * hash11(floor(p.x * 5.1));
  colour *= 1.0 - 0.30 * smoothstep(0.16, -0.16, p.y - towers) * (1.0 - lift * 0.5);
  let power = mix(0.42, 1.0, 1.0 - day());
  colour += discs(p, 4.6, 0.050, blur, 3.0, 0.52) * 0.46 * power;
  colour += discs(p + vec2f(0.13, 0.05), 2.5, 0.095, blur, 21.0, 0.34) * 0.62 * power;
  colour += discs(p + vec2f(0.4, 0.2), 1.45, 0.150, blur, 44.0, 0.05) * 0.50 * power;
  colour += traffic(p, -0.62, 0.050, tone(3), blur) * power;
  colour += traffic(p, -0.79, -0.066, mix(tone(2), vec3f(1.0), 0.35), blur) * power;
  return colour;
}

struct Wet { bend: vec2f, body: f32, wiped: f32, shine: f32 }

fn bead(d: vec2f, radius: f32) -> vec3f {
  let r = length(d) / radius;
  let inside = smoothstep(1.0, 1.0 - max(pixel() * 1.6 / radius, 0.06), r);
  return vec3f(d / radius, inside);
}

fn still_beads(p: vec2f, scale: f32, salt: f32, wet_in: Wet) -> Wet {
  var wet = wet_in;
  let g = p * scale;
  let c = floor(g);
  let r = hash22(c + salt);
  let s = hash22(c + salt + 13.0);
  let life = fract(seconds() * (0.006 + 0.010 * s.x) + r.x);
  let grown = smoothstep(0.0, 0.12, life) * smoothstep(1.0, 0.80, life);
  let radius = (0.06 + 0.24 * s.y * s.y) * grown;
  if (s.x < 0.34 || radius < 0.02) { return wet; }
  let d = (g - c - 0.32 - 0.36 * r) * vec2f(1.0, 0.92 + 0.2 * r.y);
  let b = bead(d + vec2f(0.0, 0.10 * d.x * d.x), radius);
  if (b.z > wet.body) {
    wet.bend = b.xy;
    wet.body = b.z;
    wet.shine = smoothstep(0.34, 0.12, distance(b.xy, vec2f(-0.38, 0.46)));
  }
  return wet;
}

fn runners(p: vec2f, columns: f32, salt: f32, wet_in: Wet) -> Wet {
  var wet = wet_in;
  let tall = 1.9;
  let column = floor(p.x * columns);
  let own = hash22(vec2f(column, salt));
  let pace = 0.028 + 0.050 * own.y;
  let y = p.y + seconds() * pace + own.x * 9.0;
  let row = floor(y / tall);
  let id = hash22(vec2f(column + salt * 3.0, row));
  let v = y - row * tall;
  let clock = seconds() * (0.22 + 0.25 * id.x) + id.y * TAU;
  let slip = 0.13 * (sin(clock) + 0.5 * sin(clock * 2.0 + 1.0));
  let centre_y = 0.42 + slip;
  let world_y = p.y;
  let sway = noise(vec2f(world_y * 2.3 + own.x * 40.0, column * 1.7 + salt)) * 0.20;
  let centre_x = (column + 0.5 + sway + (id.x - 0.5) * 0.25) / columns;
  let radius = (0.105 + 0.10 * id.y) / columns;
  let d = vec2f(p.x - centre_x, v - centre_y);
  let above = d.y;
  let track = radius * 0.72 * (1.0 - 0.35 * smoothstep(0.0, 0.9, above));
  let path = smoothstep(track, track * 0.55, abs(d.x)) * step(0.0, above) * smoothstep(1.15, 0.25, above);
  wet.wiped = max(wet.wiped, path);
  let drip = vec2f(d.x, (fract(p.y * columns * 1.6) - 0.5) / (columns * 1.6));
  let left = hash22(vec2f(floor(p.y * columns * 1.6), column + salt));
  let small = bead(drip + vec2f((left.x - 0.5) * radius * 0.7, 0.0), radius * (0.18 + 0.34 * left.y) * smoothstep(1.2, 0.1, above));
  if (above > radius && small.z * step(left.x, 0.7) > wet.body && above < 1.1) {
    wet.bend = small.xy;
    wet.body = small.z;
    wet.shine = 0.0;
  }
  let stretch = select(1.0, 0.70, above > 0.0);
  let head = bead(vec2f(d.x * (1.0 + 0.35 * smoothstep(0.0, radius, above)), d.y * stretch), radius);
  if (head.z > 0.0 && head.z >= wet.body * 0.5) {
    wet.bend = head.xy;
    wet.body = max(wet.body, head.z);
    wet.shine = smoothstep(0.30, 0.10, distance(head.xy, vec2f(-0.36, 0.44)));
  }
  return wet;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  var wet = Wet(vec2f(0.0), 0.0, 0.0, 0.0);
  wet = still_beads(p, 21.0, 5.0, wet);
  wet = still_beads(p + 0.37, 11.0, 71.0, wet);
  wet = runners(p, 3.1, 2.0, wet);
  wet = runners(p + vec2f(0.21, 0.4), 5.3, 8.0, wet);
  let clear = max(wet.wiped, wet.body);
  var look = p + vec2f(noise(p * 3.0), noise(p * 3.0 + 5.0)) * 0.012;
  if (wet.body > 0.0) {
    let r2 = dot(wet.bend, wet.bend);
    look = mix(look, p * 0.35 - wet.bend * (0.42 + 0.55 * r2) * vec2f(1.0, 0.95) + vec2f(0.0, -0.12), wet.body);
  }
  var colour = street(look, mix(0.055, 0.004, clear));
  let mist = 0.40 * (1.0 - clear) * (0.75 + 0.5 * soft_fbm(p * 1.3 + 3.0, 3));
  colour = mix(colour, tone(5), mist);
  let speck = soft(p * 150.0) * (1.0 - clear);
  colour *= 1.0 + (speck - 0.5) * 0.06;
  if (wet.body > 0.0) {
    let r2 = dot(wet.bend, wet.bend);
    let rim = smoothstep(0.45, 1.0, r2);
    colour *= 1.0 - wet.body * rim * 0.62 * smoothstep(-0.7, 0.9, wet.bend.y);
    colour += tone(1) * wet.body * rim * 0.35 * smoothstep(0.2, -0.9, wet.bend.y);
    colour += mix(tone(5), vec3f(1.0), 0.5) * wet.shine * wet.body * 0.50;
  }
  return colour;
}
