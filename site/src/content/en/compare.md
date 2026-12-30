---
title: Slowlight and other live wallpaper programs
description: A fair comparison with Lively, Wallpaper Engine, Plash, Hidamari and timed wallpapers. What each does better, checked on 30 December 2026.
heading: Comparison with other tools
---

Several of these programs do more than Slowlight, and one of them may be the better choice for you. We read their pages and repositories on 30 December 2026. We did not measure their speed, so there are no such numbers here.

| Program | Systems | What it shows | Licence | Choose it when |
| --- | --- | --- | --- | --- |
| Slowlight | Windows, macOS, Linux | Scenes drawn by shaders, and your own | MIT, free | You want something calm that costs little, on more than one system |
| [Lively](https://github.com/lively-community/lively) | Windows | Videos, web pages, shaders, games | GPL-3.0, free | You use Windows and want your own videos or a large library |
| [Wallpaper Engine](https://www.wallpaperengine.io) | Windows, Android | Scenes, videos, web pages from a huge Steam workshop | Paid | You want the largest choice and an editor |
| [Plash](https://github.com/sindresorhus/Plash) | macOS | Any website | Free | You want a dashboard or a web page on the desktop |
| [Hidamari](https://github.com/jeffshee/hidamari) | Linux | Videos and web pages | GPL-3.0, free | You use Linux and have a video |
| [Hanabi](https://github.com/jeffshee/gnome-ext-hanabi) | GNOME | Videos | GPL-3.0, free | You need real motion on GNOME and accept an extension |
| [dynamic-wallpaper](https://github.com/adi1090x/dynamic-wallpaper) | Linux | Stills that change every hour | GPL-3.0, free | You prefer photographs and no motion |

## Where Slowlight is weaker

- The collection is small. Others have thousands of wallpapers.
- It has a command line and a settings file, but no window with settings yet.
- It is new. Problems that others solved years ago may still wait here.
- The programs are not signed.
- On GNOME with Wayland it cannot move. That is a limit of GNOME, and Hanabi avoids it by being an extension.

## Where it is different

- One file of one to two hundred lines draws the wallpaper on all three systems and on this website.
- The picture follows the hour of the day, with light and shadows, not only with a filter over it.
- It has no network code. You can check this in the [list of its dependencies](https://github.com/dawidolko/Slowlight/blob/main/crates/app/Cargo.toml).

Something here is wrong or out of date? [Tell us](https://github.com/dawidolko/Slowlight/issues) and we will correct it. The longer notes with links are in [research.md](https://github.com/dawidolko/Slowlight/blob/main/docs/research.md).
