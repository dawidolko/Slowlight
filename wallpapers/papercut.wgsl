/*
Papercut: nine sheets of cut paper under one lamp, which is the sun.
Each sheet has its own slowly changing opening. A sheet is dark where the sheet
above it, moved along the light, would still cover it, so shadows are long in the
morning and short at noon. At night the lamp moves behind the deepest sheet.
Colours: 0 to 4 sheets from the top to the deepest, 5 shadow by day and glow by night.
---
title = "Papercut"
summary = "Nine sheets of cut paper; their shadows follow the hour."
bake = false
fps = 20

[[palette]]
id = "canyon"
title = "Canyon"
day = ["#f3e3cd", "#eebf92", "#dd8656", "#b04e36", "#5c2530", "#5a2a2c"]
dusk = ["#d9b9a0", "#d58c62", "#b4553c", "#7a2f34", "#35182a", "#24101c"]
night = ["#15121a", "#2a1a24", "#5a2a2c", "#9a4a32", "#b0713f", "#b8643a"]

[[palette]]
id = "lagoon"
title = "Lagoon"
day = ["#f4efe2", "#c3dfd3", "#74b7b1", "#2f7f8c", "#154156", "#1d4450"]
dusk = ["#dccbb8", "#a3b9b0", "#578f94", "#26606f", "#112f44", "#10222f"]
night = ["#0b1418", "#10252c", "#174650", "#28797c", "#6fa58f", "#479584"]

[[palette]]
id = "orchard"
title = "Orchard"
day = ["#f6f0df", "#dfe0a8", "#a9bf6a", "#5f8b4c", "#294a38", "#34502f"]
dusk = ["#e6cfa8", "#c9b170", "#8b9450", "#4c6a40", "#20382e", "#1c2a1c"]
night = ["#10140f", "#1a2417", "#33491f", "#6f8033", "#aa9c58", "#95893c"]

[[palette]]
id = "paper-white"
title = "Paper White"
day = ["#fbfaf7", "#f1efea", "#e5e2dc", "#d4d0c9", "#bdb8b1", "#77706c"]
dusk = ["#ecdccb", "#e0cbb8", "#cfb5a2", "#b59889", "#917672", "#4b3a40"]
night = ["#17171a", "#222226", "#3a393d", "#6b6660", "#a39b8f", "#9c8b73"]
*/

const SHEETS: i32 = 9;

fn sheet_colour(k: f32) -> vec3f {
  let place = k * 4.0 / f32(SHEETS - 1);
  let i = i32(min(floor(place), 3.0));
  return mix(tone(i), tone(i + 1), place - f32(i));
}

/* x: above zero there is a hole in sheet k, below zero there is paper. yz: its slope. */
fn opening(p: vec2f, k: f32) -> vec3f {
  let t = seconds() * 0.0045;
  let large = noised(p * 0.78 + vec2f(t, -0.7 * t) + 5.0);
  let own = noised(p * 1.45 + vec2f(-0.8 * t, t) + k * 0.23 + 30.0);
  let fine = noised(p * 3.3 + k * 0.61 + vec2f(0.3 * t, 0.5 * t));
  let value = large.x * 0.95 + own.x * 0.42 + fine.x * 0.11 - (k * 0.128 - 0.60);
  return vec3f(value, large.yz * 0.741 + own.yz * 0.609 + fine.yz * 0.363);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let height = abs(sun_y());
  let reach = mix(0.105, 0.028, smoothstep(0.0, 1.0, height));
  let towards = normalize(vec2f(sun_x() * 1.3, 0.55 + 0.4 * height)) * reach;
  let inner = night();
  let last = f32(SHEETS - 1);
  let fibre = (soft(p * vec2f(260.0, 190.0)) - 0.5) * 0.6 + (soft(p * vec2f(34.0, 120.0) + 9.0) - 0.5) * 0.4;

  var colour = vec3f(0.0);
  var open = 1.0;
  for (var i = 0; i < SHEETS; i++) {
    let k = f32(i);
    var cover = 1.0;
    var away = -1.0;
    var slope = vec2f(0.0, 1.0);
    if (i < SHEETS - 1) {
      let here = opening(p, k);
      slope = here.yz;
      away = here.x / max(length(slope), 0.15);
      cover = 1.0 - smoothstep(-pixel() * 0.8, pixel() * 0.8, away);
    }
    if (cover <= 0.0) { continue; }
    var shade = 0.0;
    if (inner < 1.0) {
      for (var j = 1; j <= min(i, 3); j++) {
        let blocked = opening(p + towards * f32(j), k - f32(j)).x;
        let blur = 0.035 + 0.05 * f32(j) * (0.4 + reach * 6.0);
        shade = max(shade, (1.0 - smoothstep(-blur, blur, blocked)) * (1.0 - 0.16 * f32(j - 1)));
      }
    }
    var paper = sheet_colour(k) * (1.0 + fibre * 0.07);
    paper = mix(paper, paper * mix(tone(5), vec3f(1.0), 0.25), shade * 0.72 * (1.0 - inner));
    if (i < SHEETS - 1) {
      let rim = exp(-abs(away) / (point_size() * 1.6));
      let facing = dot(slope, normalize(towards)) / max(length(slope), 0.01);
      paper *= 1.0 + rim * 0.22 * facing * (1.0 - inner);
      let glow = exp(away / 0.075) * 0.55 + exp(away / 0.012) * 0.45;
      paper += tone(5) * glow * inner * mix(0.10, 0.75, k / last);
    } else {
      let centre = p - vec2f(0.0, -0.1);
      paper *= 1.0 + inner * 0.35 * exp(-dot(centre, centre) * 0.9);
    }
    colour += open * cover * paper;
    open *= 1.0 - cover;
    if (open < 0.004) { break; }
  }
  return colour;
}
