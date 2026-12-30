/*
Pleat: one sheet of folded paper that breathes.
The sheet has a fold that maps every facet to a slanted parallelogram. A slow wave
opens and closes the folds, and the sun of the hour decides which side is bright.
At night small lamps wander behind the paper.
Colours: 0 paper one end, 1 paper other end, 2 shaded side, 3 deep fold, 4 light on the paper, 5 lamp behind it.
---
title = "Pleat"
summary = "A folded sheet that opens and closes as slowly as breath."
fps = 20

[[palette]]
id = "porcelain"
title = "Porcelain"
day = ["#f3efe8", "#dfe6ea", "#a9b4bf", "#66727f", "#ffffff", "#ffe2b0"]
dusk = ["#f0c9b0", "#b9a5bd", "#7c6a86", "#433a55", "#ffe6cc", "#ffc27a"]
night = ["#2b3140", "#1a2233", "#10151f", "#070a10", "#8fa3c2", "#ffb765"]

[[palette]]
id = "tangerine"
title = "Tangerine"
day = ["#f7b267", "#ee6c4d", "#b23a48", "#6d213c", "#ffe8c2", "#fff0c0"]
dusk = ["#e98a5b", "#b8405e", "#6f2654", "#371338", "#ffd0a0", "#ffd27a"]
night = ["#3d1a2b", "#25102a", "#160919", "#09040c", "#c06a6a", "#ff9a4d"]

[[palette]]
id = "lagoon-paper"
title = "Lagoon Paper"
day = ["#c8ece2", "#5fb8b8", "#23708a", "#123f5c", "#ffffff", "#fff3c4"]
dusk = ["#9cc6c4", "#4d7fa6", "#2b4a7d", "#1a2550", "#ffe0cd", "#ffcf8f"]
night = ["#123845", "#0b2238", "#071424", "#030912", "#6fb3c4", "#9be8d8"]

[[palette]]
id = "ultraviolet"
title = "Ultraviolet"
day = ["#e9d5f5", "#b48be0", "#7447b0", "#3f2372", "#ffffff", "#ffe6f4"]
dusk = ["#d9a3cf", "#8a58b8", "#50308a", "#291a55", "#ffd9e4", "#ffb0c8"]
night = ["#2b1b48", "#180f33", "#0e0820", "#06030f", "#9a7fd0", "#e08cff"]
*/

const WIDE: f32 = 0.235;
const TALL: f32 = 0.205;
const SLANT: f32 = 0.092;

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let q = turn(0.16) * p;
  let column = floor(q.x / WIDE);
  let u = q.x / WIDE - column;
  let odd = column - 2.0 * floor(column * 0.5);
  let zig = select(u - 0.5, 0.5 - u, odd > 0.5) * SLANT * 2.0;
  let row = floor((q.y - zig) / TALL);
  let v = (q.y - zig) / TALL - row;
  let even = row - 2.0 * floor(row * 0.5);

  let middle = vec2f(column + 0.5, row + 0.5);
  let wave = sin(middle.x * 0.41 + middle.y * 0.23 - t * 0.115) + sin(middle.y * 0.37 - middle.x * 0.17 + t * 0.083 + 1.3);
  let open = 0.55 + 0.25 * wave;
  let side = select(1.0, -1.0, odd > 0.5);
  let up = select(1.0, -1.0, even > 0.5);
  let normal = normalize(vec3f(side * open * 0.62, up * open * 0.95, 1.0));

  let high = mix(0.45, 1.15, saturate1(abs(sun_y())));
  let light = normalize(vec3f(sun_x() * 1.15, 0.55, high));
  let level = dot(normal, light) / light.z;
  let place = saturate1(0.5 + 0.30 * q.x / aspect() + 0.32 * q.y + 0.10 * sin(middle.x * 1.7 + middle.y * 2.3));
  var paper = mix(tone(1), tone(0), place);
  let shade = smoothstep(1.02, 0.25, level);
  var colour = mix(paper, tone(2), shade * 0.80);
  colour = mix(colour, tone(4), 0.55 * smoothstep(1.05, 1.75, level));

  /* A facet is darker beside a valley and carries a thin bright line on a ridge. */
  let valley_y = select(1.0 - v, v, even > 0.5) * TALL;
  let ridge_y = select(v, 1.0 - v, even > 0.5) * TALL;
  let valley_x = select(u, 1.0 - u, odd > 0.5) * WIDE;
  let ridge_x = select(1.0 - u, u, odd > 0.5) * WIDE;
  let fold = 0.40 * exp(-valley_y * 26.0) + 0.26 * exp(-valley_x * 30.0);
  colour = mix(colour, tone(3), saturate1(fold * (0.55 + open * 0.6)));
  let line = max(smoothstep(0.0035 + pixel(), 0.0, ridge_y), smoothstep(0.0030 + pixel(), 0.0, ridge_x) * 0.8);
  colour = mix(colour, tone(4), line * 0.38);

  /* Fibres of the paper, still and faint. */
  colour *= 1.0 + 0.035 * noise(q * vec2f(90.0, 34.0)) + 0.03 * noise(q * 9.0);

  let dark = 1.0 - day();
  if (dark > 0.0) {
    var glow = 0.0;
    for (var i = 0; i < 3; i++) {
      let n = f32(i);
      let path = vec2f(1.15 * aspect() * 0.7 * sin(t * (0.021 + 0.006 * n) + n * 2.2), 0.62 * cos(t * (0.027 - 0.005 * n) + n * 1.7));
      let d = distance(mix(p, turn(-0.16) * (middle * vec2f(WIDE, TALL)), 0.72), path);
      glow += exp(-d * d * 5.5);
    }
    let thin = 0.55 + 0.45 * exp(-min(valley_y, valley_x) * 20.0) - 0.25 * exp(-ridge_y * 30.0);
    colour += tone(5) * glow * thin * 0.62 * dark * (0.45 + 0.55 * night());
  }
  return colour;
}
