# Known weak points

- No window with settings. Everything goes through the command line and `config.toml`.
- Windows: after Explorer restarts, the wallpaper has to be started again.
- X11 with Xfce, Cinnamon or MATE: their desktop window is opaque, so either it or the wallpaper hides the other.
- KDE Plasma on Wayland: the background layer lies over the desktop icons.
- Locked screens on Wayland are seen only when logind sets `LockedHint`. Most lockers also stop the frame callbacks, which has the same effect.
- The scale stays at 0.75 where the graphics card gives no timestamps.
