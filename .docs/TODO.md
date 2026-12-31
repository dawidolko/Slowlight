# Slowlight: TODO

Work list for any coding agent or person. Read `AGENTS.md`, [architecture](architecture.md) and [roadmap](roadmap.md) first. Tick a task only after its check passes.

## State (2026-12-31)

Version 0.7.0 in the code and on https://slowlight.dawidolko.pl; the newest programs to download are 0.6.0. CI starts the real program on Windows Server 2025, macOS 26 and Ubuntu 26.04 (X11 and Wayland) on every push. No person has tried it on a desktop at home yet.

Progress: 38% (5 of 13 tasks of this list are done, each counts as one).

## Who can take what

| Who | Open tasks | Start with |
| --- | --- | --- |
| An agent alone | 2 | Old sentence about the window.<br>Windows after a restart of Explorer. |
| An agent, then a person reads it | 1 | Packages. |
| Any person | 3 | Desktops nobody has tried.<br>The window and the icon by hand.<br>Screen readers. |
| The owner | 2 | Release 0.7.0 or not.<br>Signed programs. |
| The lawyer | 0 | nothing |

## Known weak points

- X11 with Xfce, Cinnamon or MATE: their desktop window is opaque, so either it or the wallpaper hides the other.
- KDE Plasma on Wayland: the background layer lies over the desktop icons.
- Locked screens on Wayland are seen only when logind sets `LockedHint`. Most lockers also stop the frame callbacks, which has the same effect.
- The scale stays at 0.75 where the graphics card gives no timestamps.

## Open

- [ ] **Old sentence about the window.** `site/src/content/en/accessibility.md` and its Polish twin still say that the program has no window with settings, although 0.6.0 brought it; item 2 of the roadmap, the tray icon, is done too. Who: agent.
- [ ] **Windows after a restart of Explorer.** The wallpaper has to be started again by hand; notice the restart and attach to the new desktop window. Who: agent.
- [ ] **Release 0.7.0 or not.** `Cargo.toml` and the changelog say 0.7.0, the last tag is `v0.6.0`. The changelog says the programs work as before, so decide if a new download is worth it; a tag `v0.7.0` starts `release.yml`. Who: person (the owner).
- [ ] **Desktops nobody has tried.** Hyprland, KDE Plasma, Xfce, Cinnamon, Windows 10 and a Mac with an Intel processor; report through the issue form "works or not". Who: person.
- [ ] **The window and the icon by hand.** A click on the icon and its menu, the icon on GNOME, KDE Plasma and Xfce, the first start after a download with a browser, start with the system after a real login, several physical screens. Who: person.
- [ ] **Screen readers.** The window and the website with VoiceOver, NVDA or Orca. Who: person.
- [ ] **Packages.** Homebrew, winget and AUR, Flathub if the layer shell allows it: an agent writes the manifests, a person submits them. Who: agent; review by a person.
- [ ] **Signed programs.** Certificates cost money; without them Windows and macOS warn at the first start. Who: person (the owner).

## Done

- [x] Wallpapers behind the icons on Windows, macOS, X11 and Wayland, checked in CI with pictures of the desktop.
- [x] The wallpaper stops when a window covers it, checked in CI.
- [x] A window with a gallery and settings, in English and Polish (0.6.0).
- [x] An icon in the menu bar or beside the clock: pause, next wallpaper, open the window (0.6.0).
- [x] Website in two languages with an accessibility panel and a light and a dark theme (0.7.0).
