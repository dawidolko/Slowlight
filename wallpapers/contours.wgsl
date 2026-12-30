/*
Contours: a map of land that never stops forming.
Two noise fields drift in opposite directions, so hills rise and sink where they
stand. Line width comes from the slope of the field, which keeps it even.
Colours: 0 lowland, 1 highland, 2 contour line, 3 water, 4 light side, 5 shaded side and grid.
---
title = "Contours"
summary = "A topographic map whose hills rise and sink a few metres a minute."
bake = false
fps = 15

[[palette]]
id = "survey"
title = "Survey"
day = ["#e9e6d2", "#f4ead8", "#9a5a34", "#a9cbd3", "#fffdf3", "#7d8a72"]
dusk = ["#d9c3a5", "#e6c9a8", "#8a4630", "#7f9fae", "#ffe3b8", "#6e5a5c"]
night = ["#1c2422", "#262c27", "#b57a4e", "#11191f", "#33403a", "#0c100f"]

[[palette]]
id = "blueprint"
title = "Blueprint"
day = ["#2f5f8f", "#3a6d9d", "#e8f1f6", "#234c78", "#4d82b2", "#1d4169"]
dusk = ["#28486f", "#33547a", "#f0dcc4", "#1c3557", "#48688f", "#162a47"]
night = ["#0d1a2a", "#122236", "#8fb1cc", "#091320", "#1a3049", "#060d16"]

[[palette]]
id = "moss"
title = "Moss"
day = ["#c3cfa6", "#e4e2be", "#44573a", "#86aeb0", "#f6f5da", "#5f7550"]
dusk = ["#98a07a", "#cdb98c", "#33402e", "#5f7f86", "#f0d6a0", "#47513f"]
night = ["#131a13", "#1b231a", "#7f9a6c", "#0b1214", "#27331f", "#070a07"]

[[palette]]
id = "ink"
title = "Ink"
day = ["#f3f1ec", "#fbfaf7", "#1d1d1f", "#dcdedf", "#ffffff", "#b9b7b1"]
dusk = ["#d8d2ca", "#e6dfd5", "#241f22", "#bcbcc0", "#f8ecdc", "#948d8a"]
night = ["#101012", "#17171a", "#c9c6c0", "#0a0a0c", "#242428", "#050506"]
*/

fn land(p: vec2f) -> vec3f {
  let t = seconds() * 0.0035;
  let a = vec2f(cos(0.7), sin(0.7)) * t;
  var value = 0.0;
  var slope = vec2f(0.0);
  var scale = 0.70;
  var amplitude = 0.62;
  for (var i = 0; i < 4; i++) {
    let side = 1.0 - 2.0 * f32(i & 1);
    let one = noised(p * scale + a * side + f32(i) * 13.7 + 2.0);
    let two = noised(p * scale * 1.13 - a * side * 1.21 + f32(i) * 29.1 + 40.0);
    value += amplitude * (one.x + two.x);
    slope += amplitude * scale * (one.yz + two.yz * 1.13);
    scale *= 2.05;
    amplitude *= 0.40;
  }
  return vec3f(value, slope);
}

fn stroke(value: f32, slope: f32, width: f32) -> f32 {
  let gap = abs(fract(value - 0.5) - 0.5) / max(slope, 0.0001);
  return 1.0 - smoothstep(width - pixel() * 0.75, width + pixel() * 0.75, gap);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let ground = land(p);
  let height = ground.x;
  let steep = length(ground.yz);
  let light = normalize(vec2f(sun_x() * 1.2, 0.75));
  let relief = dot(ground.yz, -light) * -0.55;
  let level = -0.20;
  let interval = 0.056;
  let unit = point_size();

  var colour = mix(tone(0), tone(1), smoothstep(level, 0.75, height));
  let bright = saturate1(-relief);
  let dark = saturate1(relief);
  colour = mix(colour, tone(4), bright * 0.75);
  colour = mix(colour, tone(5), dark * 0.62);

  let fine = stroke(height / interval, steep / interval, unit * 0.46);
  let bold = stroke(height / (interval * 5.0), steep / (interval * 5.0), unit * 0.95);
  let crowded = 1.0 - smoothstep(0.10, 0.34, steep / interval * unit);
  colour = mix(colour, tone(2), fine * 0.74 * crowded);
  colour = mix(colour, tone(2), bold * 0.95);

  let under = level - height;
  let shore = smoothstep(-pixel(), pixel(), under / max(steep, 0.05));
  if (shore > 0.0) {
    let away = under / max(steep, 0.35);
    var water = mix(tone(3), tone(5), saturate1(under * 0.55) * 0.35);
    let ring = stroke(pow(max(under, 0.0) * 9.0, 0.62), 0.62 * 9.0 * steep * pow(max(under * 9.0, 0.02), -0.38), unit * 0.34);
    water = mix(water, tone(2), ring * 0.42 * exp(-under * 7.0));
    water = mix(water, tone(4), 0.10 * (1.0 - smoothstep(0.0, 0.05, away)));
    colour = mix(colour, water, shore);
  }
  let coast = 1.0 - smoothstep(unit * 0.75, unit * 0.75 + pixel() * 1.5, abs(under) / max(steep, 0.05));
  colour = mix(colour, tone(2), coast);

  let grid = abs(fract(p / 0.5 + 0.5) - 0.5) * 0.5;
  let cross = min(max(grid.x, grid.y * 0.0 + step(0.022, grid.y)), max(grid.y, step(0.022, grid.x)));
  let mark = 1.0 - smoothstep(unit * 0.3, unit * 0.3 + pixel(), cross);
  colour = mix(colour, tone(2), mark * 0.55);

  let paper = soft(p * 210.0) * 0.6 + soft(p * 90.0) * 0.4 - 0.5;
  return colour * (1.0 + paper * 0.035);
}
