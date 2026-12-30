/*
Tideline: the sea from above, washing a beach.
The distance to the shore drives everything: depth, the lines of breaking waves,
the thin sheet that runs up the sand and the dark strip it leaves behind.
Colours: 0 deep water, 1 shallow water, 2 dry sand, 3 wet sand, 4 foam, 5 glitter, and glowing plankton at night.
---
title = "Tideline"
summary = "Waves from above, a sheet of foam running up the sand and sliding back."
bake = false
fps = 30

[[palette]]
id = "atlantic"
title = "Atlantic"
day = ["#12566b", "#5fb3ac", "#e6d3b0", "#b3946d", "#fbfdf8", "#ffffff"]
dusk = ["#2b3f5c", "#a08a94", "#e2ad84", "#8f5f52", "#ffe9d2", "#ffc48a"]
night = ["#050c15", "#0f2630", "#2f343a", "#181c22", "#8fa9b4", "#4fd6d8"]

[[palette]]
id = "baltic"
title = "Baltic"
day = ["#33574f", "#8aa595", "#eadfc6", "#b9a688", "#fafaf3", "#f6f4e4"]
dusk = ["#33404a", "#97898a", "#dcb999", "#8a6d60", "#fbe6d3", "#f6b98a"]
night = ["#070d0e", "#14211f", "#35352f", "#1c1d1b", "#9fada6", "#b7cdbb"]

[[palette]]
id = "black-sand"
title = "Black Sand"
day = ["#1c4a5a", "#6d9ca2", "#5a5856", "#2d2d30", "#f7faf9", "#ffffff"]
dusk = ["#22304a", "#8a7285", "#5b4a4a", "#29222a", "#ffe0cb", "#ffb27c"]
night = ["#04090f", "#0d1c26", "#17181b", "#0a0b0d", "#93a6b1", "#6fc4ff"]
*/

fn lace(p: vec2f) -> f32 {
  let i = floor(p);
  let f = p - i;
  var first = 8.0;
  var second = 8.0;
  for (var y = -1; y <= 1; y++) {
    for (var x = -1; x <= 1; x++) {
      let g = vec2f(f32(x), f32(y));
      let r = g + hash22(i + g) * 0.86 + 0.07 - f;
      let d = dot(r, r);
      if (d < first) { second = first; first = d; } else if (d < second) { second = d; }
    }
  }
  return sqrt(second) - sqrt(first);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let across = normalize(vec2f(0.86, -0.52));
  let along = dot(p, vec2f(0.52, 0.86));
  let coast = noise(vec2f(along * 0.75, 4.0)) * 0.42 + noise(vec2f(along * 1.9, 9.0)) * 0.10;
  let shore = dot(p, across) - 0.30 + coast;

  let beat = t / 11.0 + noise(vec2f(along * 0.8, t * 0.02)) * 0.55;
  let turn_ = fract(beat);
  let number = floor(beat);
  let strength = 0.6 + 0.4 * hash11(number);
  let climb = select((1.0 - turn_) / 0.68, turn_ / 0.32, turn_ < 0.32);
  let run = sin(climb * 1.5708) * strength;
  let fingers = noise(vec2f(along * 3.4, number * 3.7)) * 0.045 + noise(vec2f(along * 9.0, number * 1.7)) * 0.012;
  let reach = run * 0.21 + fingers * (0.4 + run) - 0.05;
  let edge = shore - reach;

  let grain = soft(p * 230.0) - 0.5;
  let light = normalize(vec2f(sun_x() * 1.2, 0.5));
  let mound = noised(p * vec2f(3.1, 4.3) + 20.0);
  let tracks = noised(vec2f(along * 7.0, shore * 22.0) + noise(p * 3.0));
  var sand = tone(2) * (1.0 + grain * 0.10 + dot(mound.yz, light) * 0.035 + dot(tracks.yz, light) * 0.016 * smoothstep(0.2, 0.5, shore));
  let damp = 1.0 - smoothstep(0.12, 0.27 + noise(vec2f(along * 2.0, 2.0)) * 0.05, shore);
  let fresh = saturate1(1.0 - turn_) * smoothstep(0.0, 0.3, turn_) * (1.0 - smoothstep(0.0, 0.05, edge - 0.02));
  sand = mix(sand, tone(3) * (1.0 + grain * 0.05), damp * 0.86);
  sand = mix(sand, mix(tone(3), tone(1), 0.25), fresh * 0.35);

  let depth = saturate1(-edge * 0.62);
  let bottom = noise(p * vec2f(1.1, 1.6) + 70.0) * 0.16;
  let hue = saturate1(pow(saturate1(depth + bottom * depth * 2.0), 0.72));
  var water = mix(tone(1), tone(0), smoothstep(0.05, 0.92, hue));
  water = mix(mix(tone(3), tone(1), 0.45), water, smoothstep(0.0, 0.13, -edge));

  let flow = vec2f(t * 0.035, -t * 0.022);
  let swell = noised(vec2f(along * 1.6, shore * 5.5 + t * 0.16) + 3.0);
  let chop = noised(p * 11.0 + flow * 9.0);
  let chop_two = noised(p * 23.0 - flow * 13.0 + 8.0);
  let slope = swell.yz * vec2f(0.16, 0.30) + chop.yz * 0.20 + chop_two.yz * 0.13;
  water *= 1.0 + dot(slope, light) * 0.34;
  let sparkle = smoothstep(0.62, 0.95, dot(slope, light) + 0.18 * chop.x) * smoothstep(0.02, 0.25, -edge);
  water += tone(5) * sparkle * mix(0.34, 0.10, night()) * (0.35 + 0.65 * soft(p * 2.3 + flow));

  let far = max(-edge, 0.0);
  let row = far * 2.7 / (1.0 + far * 0.35) + t / 11.0 + noise(vec2f(along * 1.15, 5.0 + far * 0.9)) * 0.55;
  let since = fract(row);
  let broken = smoothstep(0.10, 0.75, soft(vec2f(along * 1.9 + floor(row) * 5.3, floor(row) * 3.1)) + 0.45 - far * 0.62);
  let front = smoothstep(0.0, 0.018, since) * exp(-since * 15.0);
  let trail = exp(-since * 3.6) * smoothstep(0.0, 0.03, since);
  let net = 1.0 - smoothstep(0.02, 0.16, lace(p * 9.5 + vec2f(noise(p * 3.0), noise(p * 3.0 + 9.0)) * 0.9 + flow * 2.0));
  let fine_net = 1.0 - smoothstep(0.02, 0.20, lace(p * 27.0 + vec2f(noise(p * 6.0 + 4.0), noise(p * 6.0)) * 0.9 + flow * 4.0));
  let texture_ = saturate1(net * 0.75 + fine_net * 0.55);
  var foam = broken * (front * 0.95 + trail * texture_ * 0.62);
  let shallow = exp(-far * 5.0);
  foam = max(foam, shallow * texture_ * 0.55 * smoothstep(0.30, 0.60, soft(p * 2.6 + flow * 3.0) + 0.15));

  var colour = mix(sand, water, smoothstep(pixel(), -pixel(), edge));
  let lip = exp(-abs(edge + 0.006) * 95.0) * smoothstep(0.02, 0.2, run);
  foam = max(foam * step(edge, 0.0), lip * (0.62 + 0.38 * fine_net));
  let lip_shade = exp(-max(edge, 0.0) * 60.0) * step(0.0, edge) * 0.22 * smoothstep(0.02, 0.2, run);
  colour *= 1.0 - lip_shade;
  let glow = tone(5) * night() * (front * broken * step(edge, 0.0) + lip * 0.8) * 0.55;
  return mix(colour, tone(4), saturate1(foam)) + glow;
}
