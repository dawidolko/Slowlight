/*
Blossom: a cherry branch in front of a soft spring sky.
Wood and flowers are baked in the light of the hour. A frame bends the branch a
little in the wind and lets a few petals go.
Colours: 0 high sky, 1 low sky, 2 bark, 3 petal, 4 heart of the flower, 5 far blossom.
---
title = "Blossom"
summary = "A cherry branch in the wind, letting go of a petal now and then."
bake = true
fps = 24

[[palette]]
id = "yoshino"
title = "Yoshino"
day = ["#9cc7e4", "#f4f3ee", "#5a4038", "#fdeef2", "#d4527a", "#f6c9d6"]
dusk = ["#6a6fae", "#ffc6a4", "#35252e", "#ffd9d6", "#c43f6c", "#f09aa8"]
night = ["#0a1230", "#2b3a6c", "#0a0a14", "#a9b4de", "#5c3a78", "#3c4478"]

[[palette]]
id = "apricot"
title = "Apricot"
day = ["#e8d2b0", "#fff6e6", "#6b4a34", "#fff8ee", "#e08a3a", "#f8d8b0"]
dusk = ["#a8607a", "#ffc58a", "#3c2026", "#ffe2c0", "#d8622e", "#f5a878"]
night = ["#180e22", "#4c3046", "#0c060c", "#c0a4b4", "#7c4440", "#5a3a50"]

[[palette]]
id = "white-plum"
title = "White Plum"
day = ["#b4d2c2", "#f8fbf0", "#3f4a40", "#ffffff", "#8aa83e", "#dbe8cf"]
dusk = ["#3f6a78", "#f4d8a4", "#1a2a2c", "#fdf0d8", "#b09a3a", "#b8b89c"]
night = ["#04141c", "#16404c", "#020a0c", "#a8ccd4", "#3a6a5c", "#205058"]
*/

const PARTS: i32 = 13;

/* Pieces of wood: from, to, and how thick they begin and end. */
fn part(i: i32) -> array<vec3f, 2> {
  let wood = array<array<vec3f, 2>, 13>(
    array<vec3f, 2>(vec3f(-2.60, 0.62, 0.060), vec3f(-1.45, 0.50, 0.046)),
    array<vec3f, 2>(vec3f(-1.45, 0.50, 0.046), vec3f(-0.62, 0.22, 0.034)),
    array<vec3f, 2>(vec3f(-0.62, 0.22, 0.034), vec3f(0.10, 0.20, 0.024)),
    array<vec3f, 2>(vec3f(0.10, 0.20, 0.024), vec3f(0.78, -0.06, 0.015)),
    array<vec3f, 2>(vec3f(0.78, -0.06, 0.015), vec3f(1.22, -0.05, 0.007)),
    array<vec3f, 2>(vec3f(-1.45, 0.50, 0.030), vec3f(-0.92, 0.72, 0.018)),
    array<vec3f, 2>(vec3f(-0.92, 0.72, 0.018), vec3f(-0.30, 0.78, 0.008)),
    array<vec3f, 2>(vec3f(-0.62, 0.22, 0.020), vec3f(-0.36, -0.12, 0.012)),
    array<vec3f, 2>(vec3f(-0.36, -0.12, 0.012), vec3f(-0.02, -0.34, 0.006)),
    array<vec3f, 2>(vec3f(0.10, 0.20, 0.016), vec3f(0.52, 0.46, 0.010)),
    array<vec3f, 2>(vec3f(0.52, 0.46, 0.010), vec3f(0.98, 0.50, 0.005)),
    array<vec3f, 2>(vec3f(-1.45, 0.50, 0.024), vec3f(-1.22, 0.08, 0.013)),
    array<vec3f, 2>(vec3f(-1.22, 0.08, 0.013), vec3f(-0.98, -0.16, 0.005)));
  return wood[i];
}

/* x distance to the wood, y place across it from -1 to 1, z how far along the tree. */
fn tree(p: vec2f) -> vec3f {
  var best = vec3f(9.0, 0.0, 0.0);
  let q = p + 0.030 * vec2f(noise(p * 2.3), noise(p * 2.3 + 8.0)) + 0.008 * vec2f(noise(p * 11.0), noise(p * 11.0 + 5.0));
  for (var i = 0; i < PARTS; i++) {
    let s = part(i);
    let ab = s[1].xy - s[0].xy;
    let h = saturate1(dot(q - s[0].xy, ab) / dot(ab, ab));
    let off = q - s[0].xy - ab * h;
    let thick = mix(s[0].z, s[1].z, h);
    let d = length(off) - thick;
    if (d < best.x) { best = vec3f(d, dot(off, normalize(vec2f(-ab.y, ab.x))) / thick, f32(i) + h); }
  }
  return best;
}

fn from_sun() -> vec2f { return normalize(vec2f(sun_x() * 1.1 + 0.001, 0.35 + 0.7 * abs(sun_y()))); }

/* One flower with five notched petals, seen from the front. */
fn flower(d: vec2f, size: f32, seed: vec2f) -> vec4f {
  let squash = turn(seed.x * TAU) * d * vec2f(1.0, 1.0 + 0.55 * seed.y) / size;
  let r = length(squash);
  if (r > 1.05) { return vec4f(0.0); }
  let a = atan2(squash.y, squash.x) + seed.y * 9.0;
  let k = fract(a * 5.0 / TAU + 0.5) - 0.5;
  let edge = (0.60 + 0.40 * pow(max(cos(k * TAU * 0.5), 0.0), 0.55)) * (1.0 - 0.11 * exp(-k * k * 260.0));
  let e = pixel() / size;
  let cover = smoothstep(e, -e, r - edge);
  let cup = 0.80 + 0.26 * smoothstep(0.1, 0.9, r) - 0.24 * smoothstep(0.30, 0.5, abs(k)) + 0.20 * dot(d / size, from_sun());
  let vein = 0.04 * sin(k * 60.0) * smoothstep(0.2, 0.7, r);
  var c = tone(3) * (cup + vein);
  c = mix(c, tone(4), 0.62 * exp(-r * r * 11.0) + 0.10 * smoothstep(0.7, 1.0, r));
  let ray = fract(a * 13.0 / TAU);
  let stamen = smoothstep(0.16, 0.06, abs(ray - 0.5)) * smoothstep(0.44, 0.40, r) * smoothstep(0.08, 0.14, r);
  c = mix(c, tone(4) * 0.8, 0.42 * stamen);
  let tip = smoothstep(0.05 + e, 0.02, abs(r - 0.42)) * smoothstep(0.28, 0.14, abs(ray - 0.5));
  c = mix(c, vec3f(1.0, 0.80, 0.36) * mix(1.0, 0.35, night()), 0.85 * tip);
  return vec4f(c, cover);
}

/* The branch in colour, with its cover in the fourth channel. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  var out = vec4f(0.0);
  let w = tree(p);
  let ring = noise(vec2f(w.z * 90.0, w.y * 1.5)) * 0.5 + noise(p * 60.0) * 0.5;
  let round_ = sqrt(max(1.0 - w.y * w.y, 0.0));
  let bark = tone(2) * (0.55 + 0.55 * round_ + 0.28 * ring + 0.45 * saturate1(w.y * sign(from_sun().y)) * day());
  let c = smoothstep(pixel(), -pixel(), w.x);
  out = vec4f(bark, c);
  /* Three layers of flowers: small ones in the shade behind, whole ones in front. */
  for (var layer = 0; layer < 4; layer++) {
    let n = f32(layer);
    let grid = 0.135 - 0.010 * n;
    let g = p / grid + n * 7.3;
    for (var j = -1; j <= 1; j++) {
      for (var i = -1; i <= 1; i++) {
        let id = floor(g) + vec2f(f32(i), f32(j));
        let r = hash22(id + n * 31.0);
        let s = hash22(id + n * 31.0 + 500.0);
        let at = (id + 0.15 + 0.70 * r - n * 7.3) * grid;
        let size = grid * mix(0.36, 0.72, s.x);
        let d = p - at;
        if (dot(d, d) > size * size * 1.2) { continue; }
        let near = tree(at).x;
        let crowd = noise(at * 2.1 + 3.0) * 0.5 + 0.5;
        if (near > 0.015 + 0.10 * crowd || s.y > 0.12 + 0.62 * crowd) { continue; }
        let bud = step(0.86, r.x);
        let one = flower(d, size * mix(1.0, 0.45, bud), s);
        let shade = mix(0.62, 1.0, n / 3.0);
        out = vec4f(out.rgb * (1.0 - 0.28 * smoothstep(size * 1.1, size * 0.5, length(d + from_sun() * 0.012))), out.a);
        let petal = mix(one.rgb * shade, tone(4) * 0.9, 0.55 * bud);
        out = vec4f(mix(out.rgb, petal, one.a), max(out.a, one.a));
      }
    }
  }
  return out;
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  var colour = mix(tone(1), tone(0), smoothstep(-0.9, 1.0, p.y + 0.12 * noise(vec2f(p.x * 0.7, 2.0))));
  let sun = vec2f(sun_x() * aspect() * 0.62, -0.25 + 1.0 * abs(sun_y()));
  let d = distance(p, sun);
  let lamp = mix(vec3f(1.0, 0.97, 0.90), vec3f(0.84, 0.89, 1.0), night());
  colour = mix(colour, lamp, 0.42 * exp(-d * 2.2) * mix(1.0, 0.45, night()));
  colour = mix(colour, lamp, night() * smoothstep(0.075 + 0.012, 0.075 - 0.012, d) * 0.85);
  /* Other trees far out of focus. */
  for (var layer = 0; layer < 2; layer++) {
    let n = f32(layer);
    let q = p * (1.9 - 0.6 * n) + vec2f(0.03 * sin(t * 0.10 + n), 0.02 * sin(t * 0.13)) + n * 9.0;
    for (var j = -1; j <= 1; j++) {
      for (var i = -1; i <= 1; i++) {
        let id = floor(q) + vec2f(f32(i), f32(j));
        let r = hash22(id + 70.0 + n * 9.0);
        let off = q - id - 0.1 - 0.8 * r;
        let size = 0.18 + 0.38 * r.y * r.y;
        let low = smoothstep(0.9, -0.7, p.y + 0.5 * noise(vec2f(p.x * 0.9 + n * 4.0, 1.0)));
        let ball = smoothstep(size, size - 0.10, length(off));
        colour = mix(colour, tone(5), ball * (0.10 + 0.24 * low) * (0.55 + 0.45 * r.x));
      }
    }
  }
  /* The end of the branch moves most. */
  let free = smoothstep(-1.9, 1.3, p.x);
  let wind = 0.6 * sin(t * 0.37) + 0.4 * sin(t * 0.61 + 1.7) + 0.5 * noise(vec2f(t * 0.21, 4.0));
  let bend = vec2f(0.0026 * noise(vec2f(p.x * 2.0, t * 0.35)) + 0.0018 * wind, 0.0075 * wind * free + 0.0022 * noise(vec2f(p.x * 3.0 + 9.0, t * 0.45))) * (0.25 + free);
  let b = baked(uv + bend);
  colour = mix(colour, b.rgb, b.a);
  for (var i = 0; i < 11; i++) {
    let f = f32(i);
    let r = hash22(vec2f(f, 3.0));
    let s = hash22(vec2f(f, 17.0));
    let life = 26.0 + 16.0 * r.x;
    let turn_ = t / life + s.x;
    let when = fract(turn_);
    let again = hash22(vec2f(f, floor(turn_) + 50.0));
    let origin = vec2f((again.x * 2.0 - 1.0) * aspect() * 0.9 - 0.45, 0.62 + 0.5 * again.y);
    let at = origin + vec2f(when * 1.15 + 0.10 * sin(when * 21.0 + f), -2.3 * when + 0.05 * sin(when * 34.0 + f * 2.0));
    let size = mix(0.016, 0.034, s.y);
    let spin = turn(when * 19.0 * (r.y - 0.5) + f);
    var q = spin * (p - at) / size;
    if (dot(q, q) > 2.0) { continue; }
    q.y /= max(abs(sin(when * 27.0 + f * 1.3)), 0.22);
    let shape = length(vec2f(q.x * 0.85, q.y * (1.25 + 0.35 * q.x))) - 0.86 + 0.16 * exp(-pow(q.y * 6.0, 2.0)) * step(0.0, q.x);
    let e = pixel() / size + 0.10 * s.y;
    let c = smoothstep(e, -e, shape) * smoothstep(0.0, 0.04, when);
    colour = mix(colour, tone(3) * (0.82 + 0.24 * sin(when * 27.0 + f)), c * 0.95);
  }
  return colour;
}
