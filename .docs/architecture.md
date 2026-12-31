# Architecture

## A frame

1. **Baked layer** (`still_layer`, rgba16float). Only for wallpapers with `bake = true`. Drawn at once at the start and then every 60 seconds in 32 horizontal strips, one strip in a frame, into a second texture that is swapped in when complete.
2. **Scene** (`scene`, rgb10a2unorm). `paint` for every pixel, at 35% to 100% of the screen size. In the last 12 seconds of the four-hour period it is drawn twice, with the end and the start of the period, and the two are blended.
3. **Present** (`finish`). Enlarges the scene with a Catmull-Rom filter and adds noise smaller than one step of an 8-bit colour, which removes bands.

`Quality` (`quality.rs`) reads the time of finished frames from timestamp queries and moves the scale along seven fixed steps. A step up needs 240 good frames in a row and room to spare, so it cannot swing; a test runs this for 400 imaginary graphics cards. Where the card has no timestamps, as in most virtual machines, the scale stays at 0.75.

## Time

Seconds are counted from local midnight and wrap after 14,400. Because of that, two screens and a restart show the same picture, and a 32-bit float stays precise. The sun follows a sine between the sunrise and the sunset of the settings. Colours are mixed in OKLab on the processor, once per frame, six colours.

## When to draw

`policy.rs` is one pure function from settings and situation to `Run(fps)`, `Still` or `Stop`. The loops only feed it.

| System | Desktop | Covered by windows | Locked or asleep | Battery |
| --- | --- | --- | --- | --- |
| macOS | window at the desktop level, all spaces | `CGWindowListCopyWindowInfo`, area of the union | session dictionary, `CGDisplayIsAsleep` | IOKit power source |
| Windows | child of Progman (24H2 and later) or of WorkerW | `EnumWindows` with the DWM frame | input desktop cannot be opened | `GetSystemPowerStatus` |
| X11 | `_NET_WM_WINDOW_TYPE_DESKTOP`, below | `_NET_CLIENT_LIST` with frame extents | screen saver extension, logind | `/sys/class/power_supply` |
| Wayland | layer shell, background | no frame callback for 1.5 s | logind | `/sys/class/power_supply` |

macOS, Windows and X11 share the winit loop in `run.rs`. Wayland has its own loop in `wayland.rs`, because winit has no layer shell.

## One shader, four languages

WGSL goes to Metal, Direct3D 12, Vulkan and WebGPU as it is. For browsers with WebGL 2 only, `slowlight-scenes` writes GLSL ES 3.00 with naga at build time. Avoid words that WGSL reserves, such as `from`, `cast`, `target` and `move`; `cargo test -p slowlight-scenes` finds them.

## Files instead of sockets

One running copy holds a file lock. `slowlight stop` writes a file that the running copy sees within a second, and settings are read again when the modification time of `config.toml` changes. No port is open.

## The theme of the website

Every colour in `global.css` is a `light-dark()` pair, so a theme is only a `color-scheme`. The inline script `colours` in `site/src/data/early.js` runs in the head: it writes the choice from `localStorage` (`slowlight-theme`), or the wish of the system, to `<html data-theme>`, and moves `color-scheme` and `theme-color` with it. Without a script the system decides and the switch is not shown. `site/tests/theme.browser.mjs` checks all of this.

## The website as an app

The accessibility panel (`site/public/a11y/`) and the support button (`site/public/support/`) are copies of the masters in dawidolko/dawidolko; change them there. `site/public/pwa.js` registers `sw.js` and shows the install button of the footer only when the browser offers it. The service worker asks the network first for pages and keeps hashed files; `site/scripts/stamp.mjs` writes the commit into it after each build, so a deploy never serves an old page. The large stills are downloads and are never kept.

"Stop animations" in the panel sets a class on `<html>`; `live.js` treats it like the reduced motion of the system.
