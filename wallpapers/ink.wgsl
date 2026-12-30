/*
Ink: two drops of ink spreading in still water.
Every pixel asks where its water came from by walking back through a turning
flow, then reads how much ink was there. Light is absorbed the way a dye does it,
so thin ink is tinted and thick ink is deep.
Colours: 0 water, 1 water near the edge, 2 first ink, 3 second ink, 4 light, 5 settled ink.
---
title = "Ink"
summary = "Two inks folding into still water, thin where they stretch and deep where they gather."
bake = false
fps = 24

[[palette]]
id = "indigo"
title = "Indigo"
day = ["#f4f2ec", "#dfe1de", "#1f3a68", "#b5482f", "#ffffff", "#0e1a33"]
dusk = ["#ecd3bd", "#cfae9f", "#2a2c55", "#a23a2b", "#fff0dc", "#150f26"]
night = ["#0a0e16", "#05070c", "#6f9bd1", "#d98261", "#1a2333", "#c6dcf4"]

[[palette]]
id = "sumi"
title = "Sumi"
day = ["#f2efe7", "#dedad0", "#26262a", "#6e6a66", "#ffffff", "#0b0b0d"]
dusk = ["#e6d2bb", "#c6ad99", "#2a2226", "#7c5f56", "#fff2de", "#120c0f"]
night = ["#0d0d0f", "#060607", "#b9b6b0", "#6f6c69", "#1b1b1e", "#efece6"]

[[palette]]
id = "madder"
title = "Madder"
day = ["#f7eee6", "#e6d6cc", "#a02638", "#d98a2b", "#ffffff", "#4c0d1c"]
dusk = ["#f0cdb0", "#d3a48f", "#84203a", "#cf6f28", "#fff0d8", "#370a1a"]
night = ["#12090c", "#080405", "#d35a66", "#e0a050", "#26141a", "#ffd2b8"]

[[palette]]
id = "verdigris"
title = "Verdigris"
day = ["#eef3ee", "#d3dfd9", "#0f6b62", "#30507a", "#ffffff", "#06302e"]
dusk = ["#e3d8c2", "#b9b7a4", "#1c5a58", "#4a4468", "#fff3da", "#0a2326"]
night = ["#070f10", "#030707", "#5cc0ab", "#7f9ccb", "#122324", "#d0f2e4"]
*/

fn swirl(q: vec2f, t: f32) -> vec2f {
  let n = noised(q + vec2f(t, -t * 0.7));
  return vec2f(n.z, -n.y);
}

fn folded(p: vec2f, t: f32) -> vec2f {
  var q = p * 0.80;
  var scale = 0.85;
  var reach = 0.36;
  for (var i = 0; i < 9; i++) {
    q += swirl(q * scale + f32(i) * 7.3, t * (0.6 + 0.10 * f32(i))) * reach;
    if (i == 2) { scale = 1.7; reach = 0.150; }
    if (i == 4) { scale = 3.4; reach = 0.060; }
    if (i == 6) { scale = 7.5; reach = 0.021; }
  }
  return q;
}

fn dyed(colour: vec3f, amount: f32) -> vec3f {
  return exp(log(max(colour, vec3f(0.004))) * amount);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let q = folded(p, seconds() * 0.012);
  let fall = vec2f(0.0, seconds() * 0.004);
  let threads = fbm(q * vec2f(5.2, 2.6) + fall * 2.0 + 9.0, 3);
  let body = fbm(q * vec2f(0.95, 0.72) + fall + 3.1, 3) + 0.05;
  let second = fbm(q * vec2f(1.1, 0.8) - fall * 0.8 + 51.7, 3);

  let one = body + threads * 0.20;
  let two = second + threads * 0.20;
  let blur = min(fwidth(one) * 1.4, 0.5);
  let blur_two = min(fwidth(two) * 1.4, 0.5);
  let veil = smoothstep(-0.10, 0.45, one);
  let core = smoothstep(0.12, 0.42, one);
  let thread = smoothstep(0.050 + blur, 0.0, abs(one - 0.06)) * 0.050 / (0.050 + blur)
    + 0.7 * smoothstep(0.030 + blur, 0.0, abs(one - 0.21)) * 0.030 / (0.030 + blur);
  let veil_two = smoothstep(0.06, 0.50, two) * (1.0 - 0.75 * core);
  let thread_two = smoothstep(0.035 + blur_two, 0.0, abs(two - 0.10)) * 0.035 / (0.035 + blur_two) * (1.0 - core);

  let r = length(p * vec2f(0.50, 0.75));
  let lean = 0.5 + 0.35 * dot(p, normalize(vec2f(sun_x(), 0.7)));
  var water = mix(tone(0), tone(1), smoothstep(0.30, 1.30, r));
  water = mix(water, tone(4), 0.30 * saturate1(lean));

  let dye = veil * veil * 0.42 + core * 0.85 + thread * 0.30 * (1.0 - core * 0.6);
  let dye_two = veil_two * veil_two * 0.75 + thread_two * 0.32;
  var by_day = water * dyed(tone(2), dye) * dyed(tone(3), dye_two);
  by_day = mix(by_day, tone(5), core * core * 0.45);

  var by_night = water + tone(2) * (veil * veil * 0.10 + core * 0.22 + thread * 0.42);
  by_night += tone(3) * (veil_two * veil_two * 0.22 + thread_two * 0.55);
  by_night += tone(5) * thread * core * 0.25;
  return mix(by_day, by_night, night());
}
