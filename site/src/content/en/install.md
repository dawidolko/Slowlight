---
title: Install Slowlight on Windows, macOS and Linux
description: Download one small file, choose a wallpaper and start it. What to do about the warnings for unsigned programs, and how to start it with your session.
heading: Install
---

There is no installer. Unpack Slowlight anywhere you like and open its window: choose a wallpaper there, press Use this wallpaper and close the window. The settings are in one file. To remove Slowlight, delete that file and the program.

The programs are **not signed**, because a certificate costs money every year. Your system may warn you. Each part below says what you will see. You can check a download against `SHA256SUMS.txt` on the [release page](https://github.com/dawidolko/Slowlight/releases/latest), or build the program yourself.

## macOS

One download for Apple and Intel processors. In Terminal:

```
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-macos-universal.tar.gz | tar xz
open Slowlight.app
```

A file fetched with `curl` opens without a warning. If you download it with a browser instead, macOS says that it cannot check the program. Then either remove the mark that the browser has put on it:

```
xattr -dr com.apple.quarantine Slowlight.app
```

or open System Settings, Privacy & Security, scroll down and choose Open Anyway.

The wallpaper is a window at the level of the desktop, under your icons and on every space. Your own desktop picture stays as it was and comes back after `./slowlight stop`.

## Windows

For Windows 10 and 11, 64-bit. In PowerShell:

```
curl.exe -LO https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-windows-x64.zip
tar -xf slowlight-windows-x64.zip
.\slowlight-window.exe
```

If you download it with a browser and open `slowlight-window.exe` from Explorer, SmartScreen may show "Windows protected your PC". Choose More info, then Run anyway.

The wallpaper goes behind the desktop icons, in the place where Explorer keeps its own picture. If Explorer restarts, start Slowlight again.

## Linux

You need a working Vulkan or OpenGL driver, which desktop distributions install by default.

```
curl -L https://github.com/dawidolko/Slowlight/releases/latest/download/slowlight-linux-x64.tar.gz | tar xz
./slowlight-window
```

Where the wallpaper goes depends on your desktop:

- **Sway, Hyprland, KDE Plasma and other Wayland desktops with the layer shell:** the wallpaper goes on the background layer. In Plasma the layer lies above the desktop icons, because Plasma draws them together with its own wallpaper.
- **X11 with a plain window manager** such as Openbox or i3: the wallpaper is a window of the desktop type, under all others.
- **X11 with a desktop that draws its own icons** (Xfce, Cinnamon, MATE): that desktop is an opaque window. The wallpaper may hide the icons or lie behind them.
- **GNOME on Wayland:** no program can draw behind the icons there. Use the timed set below. It changes with the hour and does not move.

### A timed set for GNOME

```
./slowlight export gnome dunes --size 2560x1440
```

This saves 24 pictures and an XML file in `~/.local/share/backgrounds/slowlight`, and prints the command that turns them on. GNOME blends one picture into the next through the day, and no program runs.

## The window and the icon

The window shows every wallpaper with its colours. An icon stays in the menu bar on macOS, beside the clock on Windows and in the panel on Linux: from there you can pause, go to the next wallpaper and open the window again. GNOME shows such icons only with the [AppIndicator extension](https://extensions.gnome.org/extension/615/appindicator-support/), which Ubuntu brings along.

The window, the icon and the wallpaper are three separate processes. Closing the window gives its memory back and changes nothing on the desktop. If you want neither, use the terminal: `slowlight set dunes`, then `slowlight start`.

Your own `.wgsl` files show up in the gallery when you put them in the folder `wallpapers` beside the settings file.

## Start with your session

Tick Start with the system in the settings of the window, or run:

```
./slowlight autostart on
```

`off` takes it back. On macOS this writes a LaunchAgent, on Windows a value under Run in your part of the registry, on Linux a file in `~/.config/autostart`.

## In Lively or Plash

If you already use [Lively](https://github.com/lively-community/lively) or [Plash](https://github.com/sindresorhus/Plash), export a wallpaper as a folder with a web page:

```
./slowlight export web rain
```

Drag the folder onto Lively. In Plash choose Open Local Website. A web page costs more than the program, because it runs a browser engine.

## Build it yourself

With [Rust](https://rustup.rs) 1.95 or newer:

```
cargo install --git https://github.com/dawidolko/Slowlight slowlight slowlight-window
```

## What was really tested

Every change starts the program on real Windows Server 2025, macOS and Ubuntu machines of GitHub Actions, takes a picture of the desktop and checks that it stops under a window. On Ubuntu this runs under Openbox on X11 and in Sway on Wayland. The window and its icon are opened there too, on X11 for Ubuntu.

Nobody has tested it yet on Hyprland, KDE Plasma, Windows 10 or a Mac with an Intel processor. If you do, [tell us how it went](https://github.com/dawidolko/Slowlight/issues).
