---
title: Write your own animated wallpaper in one file
description: "A Slowlight wallpaper is one WGSL file: a header with palettes and one function that returns a colour. Try it in the live editor on this page."
heading: Write your own wallpaper
---

A wallpaper is one text file. At the top is a comment with its name and palettes, below it a function that gets a point on the screen and returns a colour. The editor above runs the same code that runs on the desktop.

## The header

```
/*
A sentence or two about the idea.
---
title = "Lanterns"
summary = "What it shows, in one sentence."
fps = 24

[[palette]]
id = "evening"
title = "Evening"
day =   ["#cfe3ea", "#f4efe2", "#d98a4b", "#7a4a35", "#fff3d6", "#2f4a52"]
dusk =  ["#54557a", "#e8a878", "#c96a3e", "#553040", "#ffd9a0", "#2a2c44"]
night = ["#0b1020", "#1c2440", "#8a5a3c", "#1a1420", "#ffcf8a", "#080a14"]
*/
```

Six colours for day, dusk and night. The engine mixes them by the height of the sun, so your code asks for `tone(2)` and gets the right shade for the hour.

## The function

```
fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let sky = mix(tone(1), tone(0), uv.y);
  let hill = soft(vec2f(p.x * 0.7 + seconds() * 0.004, 3.0)) * 0.3 - 0.3;
  return mix(tone(3), sky, smoothstep(0.0, 2.0 * pixel(), p.y - hill));
}
```

`p` is the point with the centre of the screen at zero and the height going from -1 to 1. `uv` goes from 0 to 1. The colour is linear light; the engine converts it for the screen, enlarges the picture and removes the bands.

## What you can call

| Name | Returns |
| --- | --- |
| `seconds()` | Time for motion. Starts again after four hours, with a cross-fade |
| `hour()` | Hour of the day, 0 to 24 |
| `day()`, `dusk()`, `night()` | Three shares that add up to 1 |
| `sun_x()`, `sun_y()` | Where the sun is, from -1 to 1 |
| `tone(i)` | Colour 0 to 5 of the palette at this hour |
| `noise(p)`, `soft(p)` | Smooth noise around zero |
| `fbm(p, n)` | Several layers of noise added together |
| `stars(p)` | A field of stars |
| `pixel()` | The size of one pixel in the units of `p`, for sharp edges |
| `aspect()` | Width of the screen divided by its height |

## Rules that keep it calm and cheap

1. **Slow.** If you notice the motion while you read, it is too fast.
2. **Quiet where icons are.** Keep strong contrast away from the left and right edges.
3. **Few steps.** Every loop runs for every pixel. `slowlight measure my.wgsl` tells you the price.
4. **Expensive and still?** Write a second function, `fn bake(p: vec2f, uv: vec2f) -> vec4f`, set `bake = true`, and read the result with `baked(uv)`. It runs once a minute.
5. **Your own work.** Do not paste shaders from Shadertoy or other projects; most of them may not be reused.

## Run it

Save the file as `lanterns.wgsl`, then:

```
slowlight check lanterns.wgsl
slowlight run --window --wallpaper lanterns.wgsl
slowlight set lanterns.wgsl
```

While it runs, the wallpaper changes every time you save the file. To share it, put the file in the `wallpapers` folder of [the repository](https://github.com/dawidolko/Slowlight) and open a pull request. Nothing else has to be registered.
