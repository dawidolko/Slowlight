/*
Terraces: flooded rice fields on a hillside, seen from the air.
The fields are the steps of one hill, so every bank follows its slope. The water
is a mirror: it shows the sky of the hour, the clouds in it and the low sun.
Colours: 0 high sky in the water, 1 low sky in the water, 2 banks, 3 young rice, 4 trees, 5 sun on the water.
---
title = "Terraces"
summary = "Flooded rice fields on a hillside, each one a mirror for the sky."
bake = true
fps = 20

[[palette]]
id = "first-water"
title = "First Water"
day = ["#7fb0cf", "#e6eff0", "#5b5236", "#8fb25a", "#2f5a34", "#fffbe8"]
dusk = ["#5a5f9c", "#ffb27d", "#2e2430", "#6f7a4c", "#1d2c2a", "#ffd79a"]
night = ["#0c1638", "#33487e", "#05070f", "#16262c", "#040a0c", "#cfdcff"]

[[palette]]
id = "copper"
title = "Copper"
day = ["#c9b8a6", "#fdeed6", "#6b3f28", "#b8964c", "#5a4a28", "#fffaf0"]
dusk = ["#8a4a5c", "#ff9a5c", "#32161a", "#8a5a34", "#2a1a18", "#ffe0a0"]
night = ["#1c1026", "#5a3448", "#0a0508", "#2c1c1e", "#080406", "#ffd9b8"]

[[palette]]
id = "jade"
title = "Jade"
day = ["#6fc0b4", "#eefae6", "#3a5a44", "#5fae62", "#14583c", "#fffde6"]
dusk = ["#2a6670", "#f2cf92", "#10282a", "#3f7a58", "#0a2a24", "#fff0b4"]
night = ["#04222c", "#1a5a60", "#010a0c", "#0a2c28", "#010807", "#c8fff0"]
*/

fn hill(p: vec2f) -> vec3f {
  let q = vec2f(p.x * 0.50, p.y * 0.62) + vec2f(3.1, 1.7);
  let a = noised(q);
  let b = noised(q * 2.3 + 9.0);
  let h = 0.60 * a.x + 0.17 * b.x + 0.62 * p.y + 0.10 * p.x;
  let g = (0.60 * a.yz + 0.17 * 2.3 * b.yz) * vec2f(0.50, 0.62) + vec2f(0.10, 0.62);
  return vec3f(h, g);
}

/* x water (1) or bank (0), y the number of the field, z how much rice stands in it, w light on banks and trees. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let h = hill(p);
  let steps = 13.0;
  let level = h.x * steps + 40.0;
  let n = floor(level);
  let f = level - n;
  let steep = max(length(h.yz) * steps, 0.6);
  let to_low = f / steep;
  let to_high = (1.0 - f) / steep;
  let r = hash22(vec2f(n, 3.0));
  /* Low banks divide a long step into fields. */
  let along = noise(vec2f(p.x * 0.9 - p.y * 0.5, p.y * 0.9 + p.x * 0.4) + r * 30.0) * 5.0 + p.x * 1.3 + r.x * 9.0;
  let part = floor(along);
  let gap = min(fract(along), 1.0 - fract(along)) / 3.4;
  let seed = hash22(vec2f(n, part + 60.0));
  let rough = 0.0028 * noise(p * 60.0);
  let swell = 0.5 + 0.5 * noise(p * 2.6 + r * 40.0);
  let lip = 0.0050 + rough;
  let wall = 0.010 + 0.034 * swell * swell + rough;
  let e = pixel() * 1.2;
  let water = smoothstep(lip - e, lip + e, to_low) * smoothstep(wall - e, wall + e, to_high) * smoothstep(0.0045 - e, 0.0045 + e, gap + rough);
  let sun = normalize(vec3f(sun_x() * 0.9 + 0.001, 0.35, 0.22 + 0.7 * abs(sun_y())));
  let face = normalize(vec3f(-h.yz * 0.9, 0.55));
  var light = 0.55 + 0.75 * max(dot(face, sun), 0.0) + 0.35 * (soft_fbm(p * vec2f(90.0, 120.0), 2) - 0.5);
  /* Above a field rises the slope of the next one: grass that is dark at its foot. */
  let foot = saturate1(to_high / wall);
  let grass = 0.55 + 0.9 * soft_fbm(p * vec2f(120.0, 90.0), 2);
  light *= mix(1.0, grass * mix(1.25, 0.45, foot), step(to_high, wall));
  /* Trees stand in groups, each a round crown with its shadow on the ground. */
  var kind = water;
  var crown = 0.0;
  var shade = 1.0;
  let g = p * 19.0;
  for (var j = -1; j <= 1; j++) {
    for (var i = -1; i <= 1; i++) {
      let c = floor(g) + vec2f(f32(i), f32(j));
      let s = hash22(c + 5.0);
      let at = c + 0.15 + 0.7 * s;
      let group = noise(at / 19.0 * 1.6 + 21.0) + 0.35 * noise(at / 19.0 * 4.5);
      if (group < 0.24 + 0.22 * s.y) { continue; }
      let size = 0.42 + 0.42 * s.x;
      let d = (g - at) / size;
      let leaf = 0.16 * noise(d * 2.6 + s * 40.0) + 0.09 * noise(d * 6.0 + s * 9.0);
      let up = 1.0 + leaf - length(d);
      shade = min(shade, 1.0 - 0.55 * smoothstep(-0.05, 0.35, 1.0 + leaf - length(d + sun.xy * 0.75)));
      if (up > 0.0) {
        crown = max(crown, 0.30 + sqrt(up) * (0.55 + 0.55 * dot(d, sun.xy)) + 1.2 * leaf);
      }
    }
  }
  light *= shade;
  if (crown > 0.0) {
    light = crown;
    kind = -1.0;
  } else if (shade < 1.0) {
    kind = water * mix(1.0, 0.72, 1.0 - shade);
  }
  let rice = smoothstep(0.40, 0.70, seed.x) * (0.55 + 0.45 * soft_fbm(p * vec2f(34.0, 34.0) + seed * 9.0, 3));
  return vec4f(kind, fract(seed.y * 0.98 + 0.01), rice, light);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let b = baked(uv);
  let gust = noised(vec2f(p.x * 1.3 - t * 0.03, p.y * 1.6 + t * 0.012));
  let fine = noise(vec2f(p.x * 46.0 - t * 0.35, p.y * 64.0 + t * 0.2));
  let calm = smoothstep(0.05, 0.5, gust.x);
  let shift = 0.05 * (b.y - 0.5);
  /* The sky that this field shows. Water far up the hill mirrors the low sky. */
  let high = saturate1(0.52 - 0.42 * p.y + 1.3 * shift);
  var sky = mix(tone(1), tone(0), smoothstep(0.0, 1.0, high));
  let at = vec2f(p.x * 0.75 + shift * 2.0 - t * 0.011, p.y * 1.15 + shift);
  let cloud = smoothstep(0.46, 0.74, soft_fbm(at * 1.7 + 4.0, 4));
  sky = mix(sky, mix(tone(1), vec3f(1.0), 0.55 * day()), 0.62 * cloud * mix(1.0, 0.35, night()));
  let mirror = vec2f(sun_x() * aspect() * 0.62, 0.62 - 1.05 * abs(sun_y()));
  let d = (p - mirror) * vec2f(1.0, 0.72);
  let sheet = exp(-dot(d, d) * 2.4) + 0.55 * exp(-dot(d, d) * 26.0);
  sky += tone(5) * sheet * (0.36 + 0.45 * dusk()) * mix(1.0, 0.42, night()) * (1.0 - 0.5 * cloud);
  sky *= 1.0 + 0.10 * fine * calm + 0.26 * (b.y - 0.5);
  let row = 0.80 + 0.20 * sin((p.y * 0.8 + p.x * (b.y - 0.5)) * 330.0) * smoothstep(0.012, 0.003, pixel());
  let field = mix(sky, tone(3) * (0.70 + 0.30 * row) * (0.9 + 0.12 * gust.x), 0.80 * b.z);
  let bank = mix(tone(2), tone(3), 0.85 * saturate1(1.4 * b.w - 0.25)) * b.w;
  var colour = mix(bank, field, saturate1(b.x));
  colour = mix(colour, mix(tone(4), tone(3), 0.30 * b.w) * b.w * 1.45, saturate1(-b.x));
  let mist = smoothstep(0.52, 0.86, soft_fbm(vec2f(p.x * 0.8 - t * 0.016, p.y * 1.5 - t * 0.004) + 30.0, 4));
  return mix(colour, mix(tone(1), vec3f(1.0), 0.3 * day()), 0.50 * mist * (0.45 + 0.55 * smoothstep(-0.6, 0.9, p.y)) * mix(1.0, 0.6, night()));
}
