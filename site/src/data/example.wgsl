/*
Paper lanterns drifting over a dark hill.
---
title = "Lanterns"
summary = "Paper lanterns drifting over a dark hill."
fps = 24

[[palette]]
id = "evening"
title = "Evening"
day =   ["#cfe3ea", "#f4efe2", "#d98a4b", "#7a4a35", "#fff3d6", "#2f4a52"]
dusk =  ["#54557a", "#e8a878", "#c96a3e", "#553040", "#ffd9a0", "#2a2c44"]
night = ["#0b1020", "#1c2440", "#8a5a3c", "#1a1420", "#ffcf8a", "#080a14"]
*/

fn lantern(p: vec2f, i: f32) -> f32 {
  let home = vec2f(fract(i * 0.618) * 2.0 - 1.0, fract(i * 0.381));
  let drift = vec2f(sin(seconds() * 0.05 + i), 0.0) * 0.08;
  let rise = fract(home.y + seconds() * 0.004) * 2.4 - 1.0;
  let q = p - vec2f(home.x * aspect(), rise) - drift;
  let size = 0.02 + 0.03 * fract(i * 0.237);
  return size * size / (dot(q * vec2f(1.2, 1.0), q) + size * size * 0.3);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  var colour = mix(tone(1), tone(0), smoothstep(0.1, 1.0, uv.y));
  for (var i = 1.0; i < 15.0; i += 1.0) {
    let glow = lantern(p, i);
    colour = mix(colour, tone(4), smoothstep(0.02, 2.5, glow) * (0.35 + 0.65 * night()));
  }
  let hill = soft(vec2f(p.x * 0.7, 3.0)) * 0.3 - 0.62;
  return mix(tone(5), colour, smoothstep(0.0, 2.0 * pixel(), p.y - hill));
}
