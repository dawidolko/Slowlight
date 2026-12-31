<p align="center">
  <a href="https://slowlight.dawidolko.pl"><img src="docs/readme/banner.webp" alt="Slowlight: wallpapers that follow the light of your day" width="100%"></a>
</p>

# Slowlight

> Animated wallpapers that follow the hour of the day and stop when you cannot see them

Each wallpaper is one short shader file, not a video. One small program draws it on Windows, macOS and Linux: at most 24 frames a second, asleep between them, stopped completely behind windows and on the lock screen, one frame a minute on battery. No network access, no account, no statistics.

[![CI](https://github.com/dawidolko/Slowlight/actions/workflows/ci.yml/badge.svg)](https://github.com/dawidolko/Slowlight/actions/workflows/ci.yml)
[![Website](https://github.com/dawidolko/Slowlight/actions/workflows/site.yml/badge.svg)](https://github.com/dawidolko/Slowlight/actions/workflows/site.yml)
![Rust](https://img.shields.io/badge/Rust-a800d1) ![wgpu](https://img.shields.io/badge/wgpu-a800d1) ![WGSL](https://img.shields.io/badge/WGSL-a800d1) ![WebGPU](https://img.shields.io/badge/WebGPU-a800d1) ![Astro 7](https://img.shields.io/badge/Astro-7-a800d1) ![WCAG 2.2 AA](https://img.shields.io/badge/WCAG_2.2-AA-16A34A) ![Version](https://img.shields.io/github/v/release/dawidolko/Slowlight?label=version&color=blue) ![License](https://img.shields.io/badge/License-MIT-green)

**[See them move in your browser](https://slowlight.dawidolko.pl)** · [Screenshots](#screenshots) · [Getting started](#getting-started) · [Write your own](https://slowlight.dawidolko.pl/write-your-own/)

![Four wallpapers going from sunrise to night](docs/readme/a-day-in-four-seconds.webp)

A day in four seconds, for Dunes, Papercut, Aurora and Tideline. On your desktop the same day takes a day.

## Features

- **A window to choose from**: a gallery with colours, screens and settings, and an icon in the menu bar or beside the clock. It is a separate program, so closing it gives its memory back
- **The light of your hour**: every palette has a day, a dusk and a night, and the picture moves through them with your clock
- **It stops**: behind windows, on the lock screen, while the display sleeps; on battery it draws one frame a minute
- **It keeps its budget**: the time of each frame is measured, and a slow graphics card gets a smaller picture
- **Several screens**: each one starts and stops by itself
- **Stills and exports**: a picture of any size, a timed set for GNOME, a folder for Lively, Plash or a browser
- **Your own wallpaper is one file**: the desktop changes each time you save it
- **A website that shows the real thing**: the same shaders live, a slider for the hour, filters, favourites and an editor, in a light and a dark theme, in English and Polish, installable on a phone or a computer
- **Nothing in the background but the picture**: no network code in the program, your own desktop picture is never changed

## Screenshots

| The window, light | The window, dark |
| --- | --- |
| ![The gallery with Balloons chosen](docs/readme/window-gallery-light.webp) | ![The gallery with Leadlight chosen](docs/readme/window-gallery-dark.webp) |

| Its settings | On Windows, taken in CI |
| --- | --- |
| ![Light, battery, start with the system and language](docs/readme/window-settings.webp) | ![The window on the desktop of Windows Server 2025](docs/readme/window-windows.webp) |

| Website, light | Website, dark |
| --- | --- |
| ![Home page, light theme](docs/readme/home-desktop-light.webp) | ![Home page, dark theme](docs/readme/home-desktop-dark.webp) |

| All wallpapers | One wallpaper |
| --- | --- |
| ![The gallery with its filters](docs/readme/gallery-desktop-light.webp) | ![The page of Rain](docs/readme/scene-desktop-dark.webp) |

| Phone, light | Phone, dark |
| --- | --- |
| ![Home page on a phone, light theme](docs/readme/home-mobile-light.webp) | ![Home page on a phone, dark theme](docs/readme/home-mobile-dark.webp) |

## The wallpapers

<!-- wallpapers -->
| | | |
| --- | --- | --- |
| [![Dunes](docs/readme/dunes.webp)](https://slowlight.dawidolko.pl/wallpapers/dunes/) **Dunes** Low sun over wind-cut sand, with a thin veil lifting off the crests. | [![Riverside](docs/readme/riverside.webp)](https://slowlight.dawidolko.pl/wallpapers/riverside/) **Riverside** A city across a river, where the windows light up and go out with the hour. | [![Balloons](docs/readme/balloons.webp)](https://slowlight.dawidolko.pl/wallpapers/balloons/) **Balloons** Hot-air balloons drifting over hills, lit from inside after dark. |
| [![Kelp](docs/readme/kelp.webp)](https://slowlight.dawidolko.pl/wallpapers/kelp/) **Kelp** A forest under water, with shafts of sun by day and glowing plankton at night. | [![Leadlight](docs/readme/leadlight.webp)](https://slowlight.dawidolko.pl/wallpapers/leadlight/) **Leadlight** A stained glass window that is lit by the sun of the hour. | [![Windowlight](docs/readme/windowlight.webp)](https://slowlight.dawidolko.pl/wallpapers/windowlight/) **Windowlight** The light of a window crossing a plain wall through the day. |
| [![Cloudsea](docs/readme/cloudsea.webp)](https://slowlight.dawidolko.pl/wallpapers/cloudsea/) **Cloudsea** Banks of cloud rolling past two peaks, seen from above the weather. | [![Papercut](docs/readme/papercut.webp)](https://slowlight.dawidolko.pl/wallpapers/papercut/) **Papercut** Nine sheets of cut paper; their shadows follow the hour. | [![Blossom](docs/readme/blossom.webp)](https://slowlight.dawidolko.pl/wallpapers/blossom/) **Blossom** A cherry branch in the wind, letting go of a petal now and then. |
| [![Viaduct](docs/readme/viaduct.webp)](https://slowlight.dawidolko.pl/wallpapers/viaduct/) **Viaduct** A train crossing a stone viaduct high above a valley full of mist. | [![Terraces](docs/readme/terraces.webp)](https://slowlight.dawidolko.pl/wallpapers/terraces/) **Terraces** Flooded rice fields on a hillside, each one a mirror for the sky. | [![Aurora](docs/readme/aurora.webp)](https://slowlight.dawidolko.pl/wallpapers/aurora/) **Aurora** Folded curtains of light over a snow ridge, mirrored in a still lake. |
| [![Gearwork](docs/readme/gearwork.webp)](https://slowlight.dawidolko.pl/wallpapers/gearwork/) **Gearwork** The wheels of a watch, turning at the speed of a real one. | [![Mobile](docs/readme/mobile.webp)](https://slowlight.dawidolko.pl/wallpapers/mobile/) **Mobile** Coloured shapes on wires, turning slowly before a sunlit wall. | [![Lanterns](docs/readme/lanterns.webp)](https://slowlight.dawidolko.pl/wallpapers/lanterns/) **Lanterns** Paper lanterns drifting down a river, lit when the evening comes. |
| [![Fluted](docs/readme/fluted.webp)](https://slowlight.dawidolko.pl/wallpapers/fluted/) **Fluted** The sun of this hour seen through a pane of ribbed glass. | [![Pond](docs/readme/pond.webp)](https://slowlight.dawidolko.pl/wallpapers/pond/) **Pond** Lily pads and carp from above; the flowers close for the night. | [![Hearth](docs/readme/hearth.webp)](https://slowlight.dawidolko.pl/wallpapers/hearth/) **Hearth** A snowed-in village whose windows go out one after another. |
| [![Downtown](docs/readme/downtown.webp)](https://slowlight.dawidolko.pl/wallpapers/downtown/) **Downtown** City blocks from above, with calm traffic and windows that follow the hour. | [![Tideline](docs/readme/tideline.webp)](https://slowlight.dawidolko.pl/wallpapers/tideline/) **Tideline** Waves from above, a sheet of foam running up the sand and sliding back. | [![Raked](docs/readme/raked.webp)](https://slowlight.dawidolko.pl/wallpapers/raked/) **Raked** A dry garden of combed gravel and stones, where the low sun draws every line. |
| [![Orrery](docs/readme/orrery.webp)](https://slowlight.dawidolko.pl/wallpapers/orrery/) **Orrery** Eight planets on their rings, where one second is one day. | [![Pleat](docs/readme/pleat.webp)](https://slowlight.dawidolko.pl/wallpapers/pleat/) **Pleat** A folded sheet that opens and closes as slowly as breath. | [![Beacon](docs/readme/beacon.webp)](https://slowlight.dawidolko.pl/wallpapers/beacon/) **Beacon** A lighthouse turning its beam through the sea mist after dark. |
| [![Contours](docs/readme/contours.webp)](https://slowlight.dawidolko.pl/wallpapers/contours/) **Contours** A topographic map whose hills rise and sink a few metres a minute. | [![Pines](docs/readme/pines.webp)](https://slowlight.dawidolko.pl/wallpapers/pines/) **Pines** Ridges of dark trees with mist moving between them. | [![Ink](docs/readme/ink.webp)](https://slowlight.dawidolko.pl/wallpapers/ink/) **Ink** Two inks folding into still water, thin where they stretch and deep where they gather. |
| [![Meadow](docs/readme/meadow.webp)](https://slowlight.dawidolko.pl/wallpapers/meadow/) **Meadow** Gusts crossing long grass, seed heads by day and fireflies after dark. | [![Rain](docs/readme/rain.webp)](https://slowlight.dawidolko.pl/wallpapers/rain/) **Rain** Drops running down a misted window, each one holding the street upside down. | [![Polaris](docs/readme/polaris.webp)](https://slowlight.dawidolko.pl/wallpapers/polaris/) **Polaris** Stars circling the pole at their real speed, and an engraved chart of them by day. |
<!-- /wallpapers -->

Each one has at least three palettes, and each palette has a day, a dusk and a night. Free stills in 4K and in a phone size are on the pages of the wallpapers.

## How it stays light

| Moment | What it does |
| --- | --- |
| Windows cover a screen | That screen stops. Other screens go on |
| Locked, or the display sleeps | Everything stops |
| On battery | One frame a minute, so the light still follows the hour. You can choose half or full speed |
| Between frames | Sleeps until the exact time of the next one. There is no busy loop |
| Costly parts, such as the terrain of Dunes | Drawn once a minute, in 32 strips over 32 frames |
| The graphics card works more than a fifth of the time | Draws a smaller picture and enlarges it carefully |

<!-- measured:start -->
| Wallpaper | Frames a second | Drawn size | Graphics card per frame | Processor per frame |
| --- | ---: | ---: | ---: | ---: |
| Dunes | 24 | 75% | 1.93 ms | 0.83 ms |
| Riverside | 20 | 75% | 2.63 ms | 0.79 ms |
| Balloons | 24 | 75% | 3.07 ms | 0.57 ms |
| Kelp | 24 | 75% | 5.78 ms | 0.66 ms |
| Leadlight | 15 | 75% | 2.54 ms | 0.81 ms |
| Windowlight | 24 | 75% | 1.12 ms | 0.54 ms |
| Cloudsea | 20 | 75% | 3.41 ms | 0.68 ms |
| Papercut | 20 | 75% | 7.19 ms | 0.55 ms |
| Blossom | 24 | 75% | 5.94 ms | 0.69 ms |
| Viaduct | 24 | 75% | 2.47 ms | 0.75 ms |
| Terraces | 20 | 75% | 2.64 ms | 0.74 ms |
| Aurora | 24 | 75% | 6.60 ms | 0.86 ms |
| Gearwork | 24 | 75% | 2.32 ms | 0.76 ms |
| Mobile | 24 | 75% | 5.85 ms | 0.80 ms |
| Lanterns | 24 | 55% | 7.51 ms | 0.61 ms |
| Fluted | 20 | 75% | 2.01 ms | 0.64 ms |
| Pond | 24 | 75% | 6.84 ms | 0.56 ms |
| Hearth | 20 | 75% | 4.50 ms | 0.60 ms |
| Downtown | 20 | 75% | 1.25 ms | 0.64 ms |
| Tideline | 24 | 75% | 5.52 ms | 0.67 ms |
| Raked | 20 | 75% | 2.27 ms | 0.71 ms |
| Orrery | 20 | 75% | 2.93 ms | 0.54 ms |
| Pleat | 20 | 75% | 1.54 ms | 0.60 ms |
| Beacon | 24 | 75% | 2.65 ms | 0.75 ms |
| Contours | 15 | 75% | 3.81 ms | 0.87 ms |
| Pines | 24 | 75% | 3.27 ms | 0.52 ms |
| Ink | 24 | 75% | 5.45 ms | 0.39 ms |
| Meadow | 24 | 75% | 7.13 ms | 0.66 ms |
| Rain | 24 | 65% | 7.19 ms | 0.61 ms |
| Polaris | 12 | 75% | 11.59 ms | 0.62 ms |

Measured on 31 December 2026 with `slowlight measure --size 2560x1440 --hour 13 --for 10` on an Apple M3 Pro (macOS 26.6.2, on mains power, other programs running). The first half of each run is left out. A card with so little to do runs at a low clock, which makes each frame longer, not more expensive. The whole run of 300 seconds used 11.2 seconds of processor time.
<!-- measured:end -->

Measure your own computer with `slowlight measure`. The long version is in [How it stays light](https://slowlight.dawidolko.pl/how-it-stays-light/).

## Tested on

CI starts the real program on every push, takes a picture of the desktop and fails if the wallpaper does not stop under a window.

| System | Started by | Result |
| --- | --- | --- |
| Windows Server 2025, build 26100, the same shell as Windows 11 24H2 | CI, software renderer | Behind the icons, stops when covered |
| macOS 26, Apple silicon | CI, virtual graphics card | Under the icons and the Dock, stops when covered |
| Ubuntu 26.04, X11 with Openbox | CI, software renderer | Under the windows, stops when covered |
| Ubuntu 26.04, Wayland with Sway, two outputs, one scaled 1.25 | CI, software renderer | On the background layer, stops when covered |
| Hyprland, KDE Plasma, Xfce, Cinnamon, Windows 10, Mac with Intel | nobody yet | [Tell us how it went](https://github.com/dawidolko/Slowlight/issues/new?template=works_or_not.md) |

**GNOME on Wayland** gives programs no place behind the icons, so nothing can move there. `slowlight export gnome dunes` saves 24 pictures and the timed XML that GNOME blends through the day by itself.

The window and its icon:

| System | Started by | Result |
| --- | --- | --- |
| Windows Server 2025, build 26100 | CI, software renderer | The window opens and closes, the icon stays |
| macOS 26, Apple silicon | CI, virtual graphics card | The window opens and closes, the icon is in the menu bar |
| Ubuntu 26.04, X11 with Openbox | CI, software renderer | The window opens and closes, the icon registers with D-Bus; Openbox has no panel to show it |
| Ubuntu 26.04, Wayland with Sway, two outputs | CI, software renderer | The window opens over the running wallpaper |

Not tried by a person yet:

- A click on the icon and its menu
- The icon on GNOME, KDE Plasma and Xfce
- Windows 10 and 11 on a computer at home
- A Mac with an Intel processor
- The first start after a download with a browser
- Start with the system after a real login
- Several physical screens
- Screen readers

If you try one of them, [tell us how it went](https://github.com/dawidolko/Slowlight/issues/new?template=works_or_not.md).

GNOME shows such icons only with the [AppIndicator extension](https://extensions.gnome.org/extension/615/appindicator-support/), which Ubuntu brings along. Without it, open the window from a terminal or a launcher.

## Compared with others

| | Slowlight | [Lively](https://github.com/lively-community/lively) | [Wallpaper Engine](https://www.wallpaperengine.io) | [Plash](https://github.com/sindresorhus/Plash) | [Hidamari](https://github.com/jeffshee/hidamari) |
| --- | --- | --- | --- | --- | --- |
| Systems | Windows, macOS, Linux | Windows | Windows, Android | macOS | Linux |
| Shows | shaders | videos, web, shaders | scenes, videos, web | web pages | videos, web |
| Choice | a small set, and your own | large | huge | any website | your videos |
| Settings window | yes | yes | yes | yes | yes |
| Price | free, MIT | free, GPL-3.0 | paid | free | free, GPL-3.0 |

Read on 30 December 2026. If you want videos or a big library, Lively and Wallpaper Engine are the better choice. More in the [comparison](https://slowlight.dawidolko.pl/compare/) and in [research.md](docs/research.md).

## Your own wallpaper is one file

```wgsl
/*
Two sentences about the idea.
---
title = "Hills"
summary = "One sentence about what it shows."
fps = 24

[[palette]]
id = "plain"
title = "Plain"
day =   ["#cfe3ea", "#f4efe2", "#d98a4b", "#7a4a35", "#fff3d6", "#2f4a52"]
dusk =  ["#54557a", "#e8a878", "#c96a3e", "#553040", "#ffd9a0", "#2a2c44"]
night = ["#0b1020", "#1c2440", "#8a5a3c", "#1a1420", "#ffcf8a", "#080a14"]
*/

fn paint(p: vec2f, uv: vec2f) -> vec3f {
  let sky = mix(tone(1), tone(0), uv.y);
  let hill = soft(vec2f(p.x * 0.7 + seconds() * 0.004, 3.0)) * 0.3 - 0.3;
  return mix(tone(3), sky, smoothstep(0.0, 2.0 * pixel(), p.y - hill));
}
```

```bash
slowlight run --window --wallpaper hills.wgsl
```

It changes each time you save. There is a [live editor](https://slowlight.dawidolko.pl/write-your-own/) in the browser too. To share it, put the file in `wallpapers/` and open a pull request; nothing has to be registered. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Technology Stack

| Area | Choice |
| --- | --- |
| Engine | Rust, [wgpu](https://wgpu.rs) on Metal, Direct3D 12, Vulkan or OpenGL |
| Window | [egui](https://github.com/emilk/egui) and [tray-icon](https://github.com/tauri-apps/tray-icon), in a program of its own |
| Desktop | [winit](https://github.com/rust-windowing/winit) on macOS, Windows and X11, the [layer shell](https://github.com/Smithay/client-toolkit) on Wayland |
| Wallpapers | WGSL, one file each, with its palettes in the header |
| Website | [Astro](https://astro.build), the same shaders through WebGPU, or WebGL 2 with GLSL written by [naga](https://github.com/gfx-rs/wgpu/tree/trunk/naga) |
| Tests | `cargo test`, the Node test runner, Playwright with axe-core, pictures of real desktops in CI |
| Hosting | GitHub Pages, Content-Security-Policy by meta tag |

## Getting Started

### macOS

```bash
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-macos-universal.tar.gz | tar xz
open Slowlight.app
```

### Windows (PowerShell)

```powershell
curl.exe -LO https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-windows-x64.zip
tar -xf slowlight-windows-x64.zip
.\slowlight-window.exe
```

### Linux

```bash
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-linux-x64.tar.gz | tar xz
./slowlight-window
```

That opens the window. Everything works without it too: `slowlight set dunes` and `slowlight start` in a terminal, `slowlight stop` ends it, `slowlight autostart on` starts it with your session. Your own desktop picture is never changed.

> [!IMPORTANT]
> **The programs are not signed**, because a certificate costs money every year.
>
> - macOS: a file fetched with `curl` opens normally. After a download with a browser, run `xattr -dr com.apple.quarantine Slowlight.app`, or choose Open Anyway in System Settings, Privacy & Security.
> - Windows: if SmartScreen appears, choose More info, then Run anyway.
> - Every release has `SHA256SUMS.txt`, and `cargo install --git https://github.com/dawidolko/Slowlight slowlight slowlight-window` builds it from source.

### Build it yourself

```bash
cargo run --release -p slowlight -- run --window    # one wallpaper in a window
cargo test --workspace
cargo run -p slowlight-scenes -- site/src/generated  # JSON and GLSL for the website
cd site && npm ci
npm run stills -- ../target/release/slowlight --quick
npm run dev                                          # http://localhost:4321
```

## Accessibility

The website is made for WCAG 2.2 AA: everything works from the keyboard, each motion has a pause, and with reduced motion you see stills. The switch in the header changes between the light and the dark theme; until you use it, the site follows your system. axe-core reads every page in both themes in CI. The shared accessibility panel adjusts text size, contrast and motion; it does not make a site WCAG compliant and this one does not claim it does. On the desktop, `--still` or `still = true` leaves only the light of the hour. The statement is at [/accessibility/](https://slowlight.dawidolko.pl/accessibility/).

## Project Structure

```text
Slowlight/
├── wallpapers/          One .wgsl file for each wallpaper
├── shaders/             Functions that every wallpaper may call, and the last pass
├── crates/scenes/       Headers, palettes, clock, shader check, GLSL
├── crates/app/          The program
├── crates/window/       The window and the icon
├── crates/settings/     The settings file, shared by both
├── web/                 The player for browsers and for Lively and Plash
├── site/                The website: English by default, Polish at /pl/
├── docs/                Example settings, research, pictures of this page
├── .docs/               Architecture, roadmap, known weak points
├── .tools/              Pictures and tables of this page, checks for CI
└── tests/               The clock of the website against the engine, texts
```

## Deployment

A push to `main` renders the pictures, builds the website, opens every page in a real browser and publishes it to GitHub Pages at the domain in `site/public/CNAME`. A tag `v*` builds the programs for the three systems with their checksums and makes the release.

## Support

Slowlight is free, without ads and without tracking. You can support it through [GitHub Sponsors](https://github.com/sponsors/dawidolko) (monthly or one-time) or [Buy Coffee](https://buycoffee.to/dawidolko) (one-time, BLIK or card). A star or a report from a desktop that is not in the table helps too.

## Credits

The typefaces of the website and of the window are [Familjen Grotesk](https://github.com/Familjen-Sthlm/Familjen-Grotesk) and [Atkinson Hyperlegible Next](https://www.brailleinstitute.org/freefont/), both under the SIL Open Font License. All wallpapers are our own work; [research.md](docs/research.md) names the projects whose ideas we learned from.

## License

[MIT](LICENSE) © [Dawid Olko](https://dawidolko.pl). It covers the code, the wallpapers and the stills.

## Author

**Dawid Olko**, Fullstack / AI Developer

[Website](https://dawidolko.pl) · [Portfolio](https://olkodawid.dawidolko.pl) · [CV](https://cv.dawidolko.pl) · [LinkedIn](https://www.linkedin.com/in/dawidolko/) · [GitHub](https://github.com/dawidolko)
