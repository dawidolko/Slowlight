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

/* Round bumps with creases between them, the same size across and up, so nothing looks combed. */
fn billow(q: vec2f, t: f32) -> f32 {
  let a = abs(noise(q + vec2f(0.0, t)));
  let b = abs(noise(q * 2.1 + vec2f(7.0 + t, 3.0)));
  let c = abs(noise(q * 4.3 + vec2f(2.0, 9.0 - t)));
  return min(1.9 * (0.58 * a + 0.29 * b + 0.13 * c), 1.0);
}

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let t = seconds();
  let sun_ = sun_at();
  let toward = exp(-abs(p.x - sun_.x) * 0.85);
  let high_sun = vec2f(clamp((sun_.x - p.x) * 0.8, -0.8, 0.8), 0.75) * 0.17;
  var colour = vec3f(0.0);
  var clear = 1.0;
  /* From the front to the back: most pixels are full after one or two banks. */
  for (var i = BANKS - 1; i >= 0; i--) {
    let k = f32(i) / f32(BANKS - 1);
    let depth = pow(k, 1.55);
    let level = mix(LINE + 0.015, -1.10, depth);
    let tall = mix(0.035, 0.44, depth);
    if (p.y < level + tall * 1.25) {
      let size = mix(7.5, 1.45, pow(k, 0.7));
      let roll = t * mix(0.0035, 0.011, k) * size * 0.45;
      let q = vec2f(p.x * size + k * 31.0 - roll, (p.y - level) * size + k * 17.0);
      let swell = noise(vec2f(q.x * 0.28 + 5.0, k * 5.0 + t * 0.006));
      let puff = billow(q, t * 0.010);
      let inside = 0.50 * swell + 1.10 * puff - 0.40 - (p.y - level) / tall;
      let blur = mix(0.16, 0.085, k);
      let cover = smoothstep(-blur, blur, inside);
      if (cover > 0.0) {
        let relief = puff - billow(q + high_sun, t * 0.010);
        let deep = max(inside, 0.0);
        var light = 0.05 + 0.62 * exp(-deep * 1.1) + 0.85 * relief + 0.16 * puff;
        light = saturate1(light + 0.18 * toward * exp(-deep * 3.0));
        var bank = mix(tone(3), tone(2), light);
        bank = mix(bank, tone(4), 0.26 * toward * light * light * mix(1.0, 0.5, night()));
        bank = mix(bank, tone(1), (1.0 - k) * 0.42);
        colour += clear * cover * bank;
        clear *= 1.0 - cover;
      }
    }
    if (clear < 0.004) { return colour / (1.0 - clear); }
    if (i == 3) {
      let rock = baked(uv);
      let side = saturate1(0.5 + rock.y * sign(sun_x() + 0.001) * -0.60 * smoothstep(0.0, 0.3, abs(sun_x())) + 0.10 * rock.y);
      let stone = tone(5) * (0.35 + 1.05 * side);
      let white = mix(tone(3), tone(2), side) * mix(0.96, 0.62, night());
      var hill = mix(stone, white, rock.z);
      hill = mix(hill, tone(1), 0.14 + 0.30 * smoothstep(0.10, 0.55, rock.w));
      colour += clear * rock.x * hill;
      clear *= 1.0 - rock.x;
    }
  }
  return colour + clear * sky(p);
}
