---
title: Slowlight settings, commands and config file
description: "Every command and every line of config.toml: frame rate, render scale, battery, sunrise and sunset, a playlist, and a wallpaper for each screen."
heading: Settings and commands
---

The window has the settings that most people need. All of them are in one text file, and a running wallpaper reads it again within a second after a change.

## Commands

| Command | What it does |
| --- | --- |
| `slowlight list` | Shows every wallpaper and its palettes |
| `slowlight set dunes --palette namib` | Chooses a wallpaper |
| `slowlight start`, `slowlight stop` | Runs it in the background, ends it |
| `slowlight pause`, `slowlight resume` | Holds the motion, goes on |
| `slowlight run` | Runs in this terminal; `--window` shows it in a window, `--still` draws one frame a minute |
| `slowlight still rain --size 3840x2160 --hour 22` | Saves one picture, as PNG or JPG |
| `slowlight export gnome dunes` | Saves 24 pictures and the timed XML for GNOME |
| `slowlight export web dunes` | Saves a folder with a page for Lively, Plash or a browser |
| `slowlight autostart on` | Starts it with your session; also `off` and `status` |
| `slowlight screens` | Names of the connected screens, for the config file |
| `slowlight measure` | What a frame of each wallpaper costs on your computer |
| `slowlight check my.wgsl` | Tests a wallpaper of your own |
| `slowlight config` | Path of the settings file |
| `slowlight-window` | Opens the window, and puts the icon beside the clock |
| `slowlight-window tray` | Only the icon |

## The file

`slowlight config` creates it and prints its path.

| Line | Meaning |
| --- | --- |
| `wallpaper = "dunes"` | A name from `slowlight list`, or a path to your own `.wgsl` file |
| `palette = ""` | Empty means the first palette |
| `fps = 24` | The upper limit. A wallpaper may ask for less |
| `scale = 0.0` | Size of the drawn picture against the screen. `0.0` lets the engine choose |
| `gpu_share = 0.2` | The part of the time between two frames that the graphics card may work when the engine chooses |
| `pause_when_covered = true` | No frames while windows cover the screen |
| `on_battery = "still"` | `still`: one frame a minute. `slow`: half the speed. `run`: no change |
| `still = false` | `true` draws one frame a minute, always |
| `sunrise = "06:30"`, `sunset = "20:00"` | Your day. The program does not know where you are, and does not ask |
| `hour = ""` | Empty follows your clock. `"18:30"` keeps the light at that hour |
| `playlist = []` | For example `["ink", "rain", "pines"]` |
| `change_hours = 24` | How long each one of the playlist stays |
| `language = "en"` | The language of the window: `en` or `pl` |

## A different wallpaper on each screen

```
[[screen]]
name = "DP-1"
wallpaper = "polaris"
palette = "cyanotype"

[[screen]]
name = "HDMI-A-1"
wallpaper = "rain"
```

`slowlight screens` prints the names.
