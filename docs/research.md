# Research: what exists and what people complain about

Read on 30 December 2026, before the first line of code. Star counts and dates come from the GitHub API on that day.
Only ideas were taken. No code, shader, picture or text of these projects is in this repository.

## The projects

| Project | Stars | Licence | What it is | What we learned |
| --- | ---: | --- | --- | --- |
| [Lively](https://github.com/lively-community/lively) | 20,654 | GPL-3.0 | Video, web and shader wallpapers for Windows | The best known one. Its [performance page](https://github.com/rocksdanister/lively/wiki/Performance) lists the pauses people need: full-screen apps, battery, and a check of how much of the desktop is covered |
| [Wallpaper Engine for Linux](https://github.com/Almamu/linux-wallpaperengine) | 4,818 | GPL-3.0 | Plays Steam's Wallpaper Engine files | Needs the paid program and its files; layers and Wayland are the hard part |
| [Plash](https://github.com/sindresorhus/Plash) | 4,049 | none stated | A website as the wallpaper of macOS | A web page is a fine way to share a wallpaper, but costs a whole browser engine |
| [Wallpaper Engine KDE plugin](https://github.com/catsout/wallpaper-engine-kde-plugin) | 2,681 | GPL-2.0 | The same files inside Plasma | Archived |
| [dynamic-wallpaper](https://github.com/adi1090x/dynamic-wallpaper) | 2,208 | GPL-3.0 | A script that changes a still every hour | Light through the day is loved, and 24 stills cost nothing to run. Last change in August 2023 |
| [Hidamari](https://github.com/jeffshee/hidamari) | 2,176 | GPL-3.0 | Video wallpaper for Linux | Pause works on X11 only |
| [mpvpaper](https://github.com/GhostNaN/mpvpaper) | 1,691 | GPL-3.0 | Video on wlroots compositors | The layer shell is the right place on Wayland |
| [Hanabi](https://github.com/jeffshee/gnome-ext-hanabi) | 1,656 | GPL-3.0 | Live wallpaper as a GNOME extension | Breaks with almost every GNOME release |
| [dynamic-gnome-wallpapers](https://github.com/manishprivet/dynamic-gnome-wallpapers) | 523 | MIT | Timed XML sets for GNOME | GNOME can blend stills by itself, no program needed. The pictures are by many authors, so we use none |
| [neowall](https://github.com/1ay1/neowall) | 280 | MIT | Shaders on Wayland and X11 | States plainly that GNOME on Wayland cannot be supported, because Mutter has no layer shell |

## The complaints, and the answer here

| Complaint | Where | Answer in Slowlight |
| --- | --- | --- |
| High processor use with nothing happening | [Hidamari #208](https://github.com/jeffshee/hidamari/issues/208) | A fixed low frame rate, and the thread sleeps until the exact time of the next frame |
| It should stop on battery | [Plash #14](https://github.com/sindresorhus/Plash/issues/14) | One frame a minute on battery by default, with a setting |
| People ask for a still mode | [Plash #15](https://github.com/sindresorhus/Plash/issues/15) | `--still`, and `slowlight still` saves a picture without running anything |
| Maximising a window on one screen pauses all screens | [Hidamari #227](https://github.com/jeffshee/hidamari/issues/227) | Each screen decides for itself |
| Pause detection is missing on Wayland | [Hidamari #120](https://github.com/jeffshee/hidamari/issues/120) | The compositor's own frame callbacks tell when a surface is visible |
| A Windows update broke the place behind the icons | [Lively #1915](https://github.com/lively-community/lively/issues/1915), [#1926](https://github.com/lively-community/lively/issues/1926) | Both arrangements of Explorer are handled, and CI starts the program on a real Windows desktop and keeps a picture |
| Memory grows with web wallpapers | [Lively #3143](https://github.com/lively-community/lively/issues/3143) | No browser inside; one small program |
| Analytics in the store build | [Lively #3353](https://github.com/lively-community/lively/issues/3353) | No network code at all |
| Please make a Linux version | [Lively #220](https://github.com/lively-community/lively/issues/220) | One engine for three systems from the first day |
| Each new GNOME version breaks the extension | [Hanabi #146](https://github.com/jeffshee/gnome-ext-hanabi/issues/146), [#209](https://github.com/jeffshee/gnome-ext-hanabi/issues/209) | No extension. For GNOME on Wayland we export its own timed format and say that it does not move |
| Wrong layer, hidden icons | [linux-wallpaperengine #541](https://github.com/Almamu/linux-wallpaperengine/issues/541) | Background layer on Wayland, desktop window type on X11 |

## Decisions

1. **Shaders, not video.** A video has a fixed size, weighs hundreds of megabytes at 4K and loops. A shader is a few
   kilobytes, sharp on any screen, and can follow the hour of the day.
2. **Rust, wgpu and one WGSL file for each wallpaper.** The same file runs on Metal, Direct3D 12 and Vulkan, and on the
   website through WebGPU. For browsers without WebGPU the build translates it to GLSL with naga.
3. **Slow motion is a feature.** At 24 frames a second and with movements that take minutes, a wallpaper stays in the
   background, which is where it belongs, and the graphics card sleeps most of the time.
4. **Every pause in one function** ([policy.rs](../crates/app/src/policy.rs)), with tests.
