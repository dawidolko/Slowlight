/*
Cloudsea: the view from above the weather, with two peaks standing out of it.
Ten banks of cloud lie one behind another. Each has its own billowed edge that
rolls slowly, bright on top and blue below. The peaks are the only still thing.
Colours: 0 high sky, 1 horizon, 2 cloud in light, 3 cloud in shade, 4 sun or moon, 5 rock.
---
title = "Cloudsea"
summary = "Banks of cloud rolling past two peaks, seen from above the weather."
bake = true
fps = 20

[[palette]]
id = "clear-morning"
title = "Clear Morning"
day = ["#3f86c4", "#dbeaf2", "#ffffff", "#9db8d2", "#fffdf0", "#5d6a78"]
dusk = ["#33407c", "#ffae86", "#ffd2b4", "#7d6a9c", "#ffe9b8", "#3a3350"]
night = ["#040817", "#1a2c50", "#4c648e", "#111d38", "#eaf0ff", "#070c18"]

[[palette]]
id = "rose-altitude"
title = "Rose Altitude"
day = ["#7ea4d6", "#fbe6e6", "#fffaf8", "#c9aec4", "#fffaf2", "#7a6678"]
dusk = ["#4a3478", "#ff8f8c", "#ffbfa8", "#8a4f86", "#ffe0b0", "#3c2446"]
night = ["#0a0618", "#33244e", "#6c5488", "#1e1434", "#f4e6ff", "#0a0614"]

[[palette]]
id = "slate"
title = "Slate"
day = ["#7d93a3", "#e4e8e8", "#f6f7f5", "#a3adb3", "#ffffff", "#525a5e"]
dusk = ["#48525f", "#d9b9a4", "#e8d2c2", "#76737f", "#fff0d8", "#2c3036"]
night = ["#07090d", "#252d36", "#56626e", "#161c24", "#e8eef2", "#080a0d"]
*/

const BANKS: i32 = 10;
const LINE: f32 = 0.10;

fn peak_height(x: f32) -> f32 {
  let a = x + 0.62 * aspect() * 0.55;
  let b = x - 0.52 * aspect();
  let rough = 0.045 * noise(vec2f(x * 7.0, 1.0)) + 0.022 * noise(vec2f(x * 17.0, 4.0)) + 0.010 * noise(vec2f(x * 41.0, 8.0));
  let first = 0.60 - 1.15 * abs(a) - 0.16 * smoothstep(0.0, 0.10, abs(a + 0.17) - 0.02) * step(a, -0.10);
  let second = 0.40 - 0.95 * abs(b + 0.03 * sign(b));
  return max(first, second) + rough;
}

/* The rock: x cover, y slope towards the left, z snow. */
fn bake(p: vec2f, uv: vec2f) -> vec4f {
  let top = peak_height(p.x);
  let cover = smoothstep(-pixel(), pixel(), top - p.y);
  if (cover <= 0.0) { return vec4f(0.0); }
  let below = top - p.y;
  let ridge = noised(vec2f(p.x * 5.2 + abs(p.y) * 1.6, p.y * 2.4 - p.x * 1.2));
  let detail = noised(vec2f(p.x * 13.0 + p.y * 6.0, p.y * 9.0));
  let fine = noised(vec2f(p.x * 34.0 - p.y * 14.0, p.y * 24.0));
  let slope = ridge.y * 0.50 + detail.y * 0.42 + fine.y * 0.34;
  let snow = smoothstep(-0.06, 0.12, 0.15 - below * 0.22 + 0.42 * ridge.x + 0.34 * detail.x + 0.26 * fine.x);
  return vec4f(cover, slope, snow, below);
}

fn sun_at() -> vec2f { return vec2f(sun_x() * aspect() * 0.72, LINE - 0.02 + 0.82 * abs(sun_y())); }

fn sky(p: vec2f) -> vec3f {
  let up = saturate1((p.y - LINE + 0.05) / (1.05 - LINE));
  var colour = mix(tone(1), tone(0), 1.0 - exp(-up * 2.5));
  let d = distance(p, sun_at());
  colour = mix(colour, tone(4), 0.55 * exp(-d * 2.8) * mix(1.0, 0.30, night()));
  let radius = mix(0.052, 0.045, night());
  let disc = smoothstep(radius + pixel(), radius - pixel(), d);
  let high = smoothstep(0.52, 0.85, soft_fbm(vec2f(p.x * 0.55 - seconds() * 0.0012 + p.y * 0.5, p.y * 5.0), 4)) * smoothstep(0.15, 0.5, up);
  colour = mix(colour, mix(tone(1), tone(2), 0.5), high * mix(0.42, 0.14, night()));
  if (night() > 0.0) { colour += tone(4) * stars(p) * night() * smoothstep(0.05, 0.45, up) * (1.0 - high); }
  return mix(colour, tone(4), disc);
}

/* A billowed line: rounded bumps upwards and sharp creases between them. */
fn billow(x: f32, y: f32) -> f32 {
  let a = abs(noise(vec2f(x, y)));
  let b = abs(noise(vec2f(x * 2.3 + 7.0, y * 2.1 + 3.0)));
  let c = abs(noise(vec2f(x * 5.1 + 2.0, y * 4.6 + 9.0)));
  let d = abs(noise(vec2f(x * 11.0 + 5.0, y * 9.4 + 1.0)));
  return min(1.75 * (0.46 * a + 0.30 * b + 0.16 * c + 0.08 * d), 1.0);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  var colour = sky(p);
  let rock = baked(uv);
  let sun_ = sun_at();
  for (var i = 0; i < BANKS; i++) {
    let k = f32(i) / f32(BANKS - 1);
    if (i == 3 && rock.x > 0.0) {
      let side = saturate1(0.5 + rock.y * sign(sun_x() + 0.001) * -0.60 * smoothstep(0.0, 0.3, abs(sun_x())) + 0.10 * rock.y);
      let stone = tone(5) * (0.35 + 1.05 * side);
      let white = mix(tone(3), tone(2), side) * mix(0.96, 0.62, night());
      var hill = mix(stone, white, rock.z);
      hill = mix(hill, tone(1), 0.14 + 0.30 * smoothstep(0.10, 0.55, rock.w));
      colour = mix(colour, hill, rock.x);
    }
    let depth = pow(k, 1.55);
    let level = mix(LINE + 0.015, -1.10, depth);
    let size = mix(7.5, 1.35, pow(k, 0.7));
    let roll = t * mix(0.0035, 0.011, k) * size * 0.45;
    let tall = mix(0.035, 0.42, depth);
    /* Below its own edge a bank is one tone, so a pixel far under it needs no more work. */
    if (p.y > level + tall) { continue; }
    let swell = noise(vec2f(p.x * size * 0.28 + k * 11.0 - roll * 0.3, k * 5.0 + t * 0.006));
    let puff = billow(p.x * size + k * 31.0 - roll, k * 17.0 + p.y * size * 0.55 + t * 0.012);
    let edge = level + tall * (0.42 * swell + 0.95 * puff - 0.42);
    let inside = edge - p.y;
    let blur = mix(0.004, 0.016, k) * (1.4 - puff);
    let cover = smoothstep(-blur, blur, inside);
    if (cover <= 0.0) { continue; }
    let toward = exp(-abs(p.x - sun_.x) * 0.85);
    let crease = smoothstep(0.08, 0.72, puff);
    var light = exp(-max(inside, 0.0) / (tall * 0.62)) * (0.22 + 0.90 * crease);
    light = saturate1(light + 0.20 * toward * exp(-max(inside, 0.0) / (tall * 0.25)));
    var bank = mix(tone(3), tone(2), light);
    bank = mix(bank, tone(4), 0.26 * toward * light * light * mix(1.0, 0.5, night()));
    bank = mix(bank, tone(1), (1.0 - k) * 0.42);
    colour = mix(colour, bank, cover);
  }
  return colour;
}
