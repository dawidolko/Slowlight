/*
Leadlight: a stained glass window with the real sun behind it.
Rings, rays and waves cut the pane into pieces held by lead. The light behind
moves with the hour, and clouds pass, so no piece keeps its colour for long.
Colours: 0 sky glass, 1 pale glass, 2 sun glass, 3 deep water glass, 4 light water glass, 5 light behind.
---
title = "Leadlight"
summary = "A stained glass window that is lit by the sun of the hour."
bake = true
fps = 15

[[palette]]
id = "chapel"
title = "Chapel"
day = ["#2f7fc4", "#f3e3b0", "#f28a1e", "#0f4a86", "#3fb0a8", "#fff6df"]
dusk = ["#2a3f92", "#f2b37a", "#f0561c", "#10265c", "#2f7f96", "#ffb070"]
night = ["#1a2f7c", "#a98f8a", "#c0501c", "#0c1c50", "#235f80", "#7f9ae0"]

[[palette]]
id = "rosewood"
title = "Rosewood"
day = ["#d4687a", "#fbe6cf", "#e8b23a", "#7a1f3a", "#c98a5a", "#fff3e2"]
dusk = ["#9a3560", "#f7b990", "#f08a2a", "#4c1230", "#a85a4a", "#ffb888"]
night = ["#5e2450", "#a8808a", "#b8642a", "#2c0a24", "#6e3a4a", "#a890d8"]

[[palette]]
id = "orchard"
title = "Orchard"
day = ["#8cc06a", "#f6f0c4", "#f0b429", "#1f6a4a", "#5fb08c", "#fffbe2"]
dusk = ["#4a7a50", "#f0c98a", "#ee8a2a", "#103c34", "#3a7a68", "#ffc684"]
night = ["#25523f", "#9aa088", "#b87a2a", "#0a2622", "#28584e", "#8fb8d0"]
*/

const HUB: vec2f = vec2f(0.38, -0.18);

fn shore(x: f32, i: f32) -> f32 {
  return -0.30 - 0.175 * i + (0.055 + 0.012 * i) * sin(x * (2.5 - 0.22 * i) + i * 1.9 + 0.6);
}

/* x which glass, y the number of the piece, z distance to the lead, w the surface of the glass. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  var glass = 0.0;
  var id = vec2f(0.0);
  var lead = 9.0;
  let first = shore(p.x, 0.0);
  if (p.y > first) {
    let q = p - HUB;
    let r = length(q);
    let a = atan2(q.x, q.y);
    var ring = 0.0;
    var inner = 0.0;
    var outer = 0.36;
    if (r > 0.36) { ring = 1.0; inner = 0.36; outer = 0.60; }
    if (r > 0.60) { ring = 2.0; inner = 0.60; outer = 0.98; }
    if (r > 0.98) { ring = 3.0; inner = 0.98; outer = 1.50; }
    if (r > 1.50) { ring = 4.0; inner = 1.50; outer = 2.16; }
    if (r > 2.16) { ring = 5.0; inner = 2.16; outer = 9.0; }
    var cuts = 12.0;
    if (ring > 0.0) { cuts = 24.0; }
    if (ring > 3.0) { cuts = 48.0; }
    let g = a * cuts / TAU + 0.5 * step(0.5, ring) * step(ring, 1.5);
    let k = floor(g);
    lead = min(min(outer - r, select(9.0, r - inner, ring > 0.0)), min(fract(g), 1.0 - fract(g)) * TAU / cuts * r);
    lead = min(lead, p.y - first);
    if (ring == 0.0) {
      let core = 0.15;
      lead = min(lead, abs(r - core));
      if (r < core) { lead = core - r; id = vec2f(0.0, 90.0); glass = 5.0; } else { id = vec2f(k, ring); glass = 2.0; }
    } else {
      id = vec2f(k, ring);
      let odd = abs(k + ring - 2.0 * floor((k + ring) * 0.5));
      glass = select(0.0, 1.0, odd > 0.5);
      if (ring == 1.0) { glass = select(2.0, 1.0, odd > 0.5); }
      if (ring >= 3.0 && hash21(id + 3.0) > 0.80) { glass = 4.0; }
    }
  } else {
    var i = 0.0;
    for (var k = 1; k < 5; k++) { if (p.y < shore(p.x, f32(k))) { i = f32(k); } }
    let top = shore(p.x, i);
    let low = shore(p.x, i + 1.0);
    let wide = 0.30 + 0.05 * i;
    let lean = (p.x + 0.35 * (p.y - top) * (1.0 - 2.0 * (i - 2.0 * floor(i * 0.5)))) / wide + i * 0.37;
    let k = floor(lean);
    id = vec2f(k, i + 20.0);
    lead = min(min(top - p.y, select(9.0, p.y - low, i < 4.0)) * 0.96, min(fract(lean), 1.0 - fract(lean)) * wide * 0.94);
    let r = hash21(id);
    glass = select(select(3.0, 4.0, r > 0.55), 0.0, r > 0.86);
    /* The sun lies on the water under it. */
    let middle = (k + 0.5 - i * 0.37) * wide - HUB.x;
    if (abs(middle) < 0.36 - 0.03 * i && r > 0.30) { glass = 2.0; }
  }
  let seed = hash22(id + 11.0);
  let way = turn(seed.x * TAU) * p;
  let reed = soft_fbm(way * vec2f(26.0, 5.0) + seed * 20.0, 3);
  let hammer = soft(p * 34.0) * 0.5 + soft(p * 71.0 + 4.0) * 0.3;
  let bubble = smoothstep(0.010, 0.004, abs(distance(fract(p * 5.0 + seed) , vec2f(0.5) + 0.3 * (seed.yx - 0.5)) - 0.03));
  let face = mix(reed, hammer, step(0.55, seed.y)) + 0.12 * bubble;
  return vec4f(glass, seed.x, lead, face);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let e = pixel();
  /* The kinds of glass must not be blended, so the baked layer is read at the middle of a texel. */
  let size = vec2f(textureDimensions(bake_texture));
  let b = textureLoad(bake_texture, vec2i(clamp(uv, vec2f(0.0), vec2f(0.9999)) * size), 0);
  let kind = i32(b.x + 0.5);
  var glass = tone(1) * 1.05;
  if (kind == 0) { glass = tone(0); }
  if (kind == 2) { glass = tone(2); }
  if (kind == 3) { glass = tone(3); }
  if (kind == 4) { glass = tone(4); }
  if (kind == 5) { glass = mix(tone(2), tone(1), 0.62); }
  glass = pow(glass, vec3f(0.92 + 0.42 * b.y)) * (0.80 + 0.40 * b.w);
  let sun = vec2f(sun_x() * aspect() * 0.70, -0.55 + 1.35 * abs(sun_y()));
  let d = distance(p + 0.05 * (b.w - 0.5), sun);
  let cloud = soft_fbm(vec2f(p.x * 0.65 - t * 0.022, p.y * 0.8 + t * 0.004), 4);
  let branch = soft_fbm(vec2f(p.x * 2.3 + 0.10 * sin(t * 0.23), p.y * 2.3 + 0.07 * sin(t * 0.31 + 1.0)) + 50.0, 3);
  let open = mix(0.62, 1.18, smoothstep(0.30, 0.68, cloud)) * mix(0.82, 1.08, smoothstep(0.34, 0.60, branch));
  let around = mix(0.62, 0.30, night()) + 0.10 * p.y;
  let direct = (0.95 * exp(-d * 1.25) + 0.75 * exp(-d * d * 14.0)) * mix(1.0, 0.62, night());
  let behind = tone(5) * (around * open + direct * open);
  var colour = glass * behind * 1.12;
  colour += tone(5) * 0.10 * exp(-d * d * 22.0) * (0.5 + b.w);
  /* Lead: a round bar that is dark against the light and shines a little on the inside. */
  let half = 0.0088;
  let bar = smoothstep(half + e, half - e * 0.5, b.z);
  let round_ = saturate1(1.0 - b.z / half);
  let metal = vec3f(0.020, 0.021, 0.026) + tone(5) * 0.045 * pow(round_, 2.0) * mix(1.0, 0.35, night());
  colour *= 0.55 + 0.45 * smoothstep(half * 0.6, half * 3.4, b.z);
  colour = mix(colour, metal, bar);
  return colour * (1.0 - 0.20 * smoothstep(0.7, 1.7, length(p * vec2f(0.62, 0.9))));
}
