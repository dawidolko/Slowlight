---
title: How Slowlight saves power, with measured numbers
description: "Why an animated wallpaper can be cheap: exact sleeping, a baked layer, a smaller picture, and a full stop behind windows and on the lock screen."
heading: How it stays light
---

An animated wallpaper has a bad name for a good reason: many of them play a 4K video or run a browser at 60 frames a second, all day, behind windows. Slowlight removes that work in a fixed order. The best frame is the one that is never drawn.

## 1. Do not draw when nobody can see it

Once a second the program checks each screen.

- **Windows cover the screen.** On macOS, Windows and X11 it adds up the exact area of the windows above the desktop. From 97% the screen stops completely. A single full-screen window is enough, and so are two windows side by side.
- **Wayland** does not tell programs about other windows. There the compositor asks for the next frame only when the wallpaper can be seen, and Slowlight waits for that.
- **The computer is locked or the display sleeps.** Everything stops.

Each screen decides for itself, so a film on one does not freeze the other.

## 2. Draw few frames, and sleep exactly

The limit is 24 frames a second, and some scenes ask for 12 or 15, because nothing in them moves fast enough to need more. Between frames the program hands the system the exact time of the next one and sleeps. No loop asks again and again whether it is time yet.

On battery the default is one frame a minute. The light still follows the hour.

## 3. Do the expensive part rarely

The dunes, the mountains and the forest are costly to compute, but they change only with the sun. They are drawn into a separate layer once a minute, and even that is cut into 32 strips so that no single frame is long. A normal frame reads the layer and adds what moves.

## 4. Draw a smaller picture

Soft things such as mist, sand and water do not need every pixel. The scene starts at 75% of the width and height, which is 56% of the pixels, and is enlarged with a filter that keeps edges sharp. Fine noise, smaller than one step of colour, hides the bands that a slow gradient would show.

The engine asks the graphics card how long each frame took. If the card works more than a fifth of the time between two frames, the picture becomes smaller by one step. It is a share and not a number of milliseconds, because a card with little to do lowers its clock and takes longer for the same frame. It grows back only when the larger size would clearly fit, so it does not swing between two sizes.

## 5. Use the right graphics card

A laptop with two graphics cards uses the one that draws less power. The program holds a few textures the size of the screen, and no video, browser or picture files.

## 6. Keep the window out of it

The gallery and the icon are programs of their own. The wallpaper does not know them and costs the same with or without them. The window looks once a second whether something has changed, and draws itself again only then. When you close it, all its memory goes back to the system.

The table shows the memory of the open window, the memory of the icon, and the processor time that the untouched window used in 30 seconds. The test machines of CI draw in software or on a virtual graphics card.

| System | Window | Icon | Processor |
| --- | --- | --- | --- |
| macOS 26, Apple silicon | 98 MB | 68 MB | 0.01 s |
| Windows Server 2025 | 71 MB | 13 MB | 0.03 s |
| Ubuntu 26.04, X11 | 164 MB | 9 MB | under 1 s |

Measured on 31 December 2026 by `.tools/ci/window.sh` and `.tools/ci/window-windows.ps1` in [this run](https://github.com/dawidolko/Slowlight/actions/runs/52901937928). The memory is what the system lists for the process, with the libraries that it shares with others. On Linux the system counts whole seconds only.
