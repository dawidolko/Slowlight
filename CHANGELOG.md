# Changelog

## 0.7.0 (2026-12-31)

A light and a dark theme to choose from on the website. The programs work as before.

- A switch in the header, on every page and in both languages. The first visit follows the system; your choice stays on this device.
- The page opens in the chosen theme at once, without showing the other one first.
- The header fits one row on screens from 320 px.
- The small text on the Buy Coffee button of the round support button has enough contrast.

## 0.6.0 (2026-12-31)

A window, so nobody needs a terminal.

- `slowlight-window` opens a gallery of all wallpapers: choose one, its colours and the screen, and it is on the desktop.
- Its settings: follow the hour or stay at one, sunrise and sunset, what happens on battery and behind windows, start with the system. English and Polish.
- An icon in the menu bar or beside the clock pauses, goes to the next wallpaper and opens the window.
- The window is a separate program. Closing it gives its memory back, and the wallpaper goes on without it.
- New lines in the settings file: `hour` keeps the light at one hour, `language` chooses the language of the window.
- On macOS the download now holds `Slowlight.app` too. `slowlight` works in the terminal as before.

CI opened the window on Windows Server 2025, macOS 26 and Ubuntu 26.04, and we looked at the pictures. Not tried by a person yet:

- a click on the icon and its menu
- the icon on GNOME, KDE Plasma and Xfce
- Windows 10 and 11 on a computer at home
- a Mac with an Intel processor
- the first start after a download with a browser
- start with the system after a real login
- several physical screens
- screen readers

## 0.5.0 (2026-12-31)

Five more wallpapers.

- Balloons: hot-air balloons drifting over hills, lit from inside after dark.
- Terraces: flooded rice fields on a hillside, each one a mirror for the sky.
- Leadlight: a stained glass window that is lit by the sun of the hour.
- Gearwork: the wheels of a watch, turning at the speed of a real one.
- Blossom: a cherry branch in the wind, letting go of a petal now and then.

## 0.4.0 (2026-12-31)

Five more wallpapers.

- Viaduct: a train crossing a stone viaduct over a valley full of mist.
- Mobile: coloured shapes on thin wires that turn slowly before a sunlit wall.
- Lanterns: paper lanterns drifting down a river, lit when the evening comes.
- Downtown: city blocks from above with calm traffic. The cars are half a block apart, so nobody ever has to stop.
- Raked: a dry garden of combed gravel, where the low sun draws every line.
- On a phone the two round buttons have their place in a bar beside "Use this wallpaper", so they no longer lie on the page.

## 0.3.0 (2026-12-31)

Five more wallpapers, and a website that can be installed.

- Fluted: the sun of this hour behind a pane of ribbed glass.
- Orrery: eight planets on their rings, where one second is one day.
- Kelp: a forest under water, with shafts of sun by day and glowing plankton at night.
- Cloudsea: banks of cloud rolling past two snowy peaks.
- Hearth: a village in the snow whose windows go out one after another.
- The website can be installed as an app. Without a network it opens the pages and pictures you have already seen.
- An accessibility panel for the size of the text, contrast and motion, and a page that says what works and what does not yet.
- Support in the header, the footer and beside the panel: GitHub Sponsors or Buy Coffee.
- A larger footer with all pages and the links of the project.
- Guides have a clear head, and the list beside them marks the part you are reading.

## 0.2.0 (2026-12-31)

Five new wallpapers and a new website.

- Riverside: a city across the water. Its windows keep the hours of the people in them, and few are lit late at night.
- Pond: lily pads from above with carp passing under them. The flowers close for the night.
- Windowlight: the sun through a window crosses a plaster wall, with the shadow of a branch that moves in the wind.
- Pleat: one folded sheet that slowly opens and closes, lit by the sun of the hour.
- Beacon: a lighthouse above a slow sea, with a beam that turns after sunset.
- In the gallery, "At night" keeps the own picture of a scene that is dark already.
- The website is built around one live wallpaper: a strip of all scenes, their palettes and a slider for the hour, which plays through one day by itself on the first visit.
- Every wallpaper has a full preview with its neighbours, an address that keeps the choice, and a window that writes the command for your system.
- The gallery has filters by mood, colour and light, favourites kept in your browser, and "Surprise me".
- FAQ and guides use the whole width: questions in groups with a search, and a table of what happens when.

## 0.1.0 (2026-12-30)

The first version.

- Ten animated wallpapers that follow the hour of the day, with 34 palettes: Dunes, Tideline, Papercut, Aurora, Contours, Pines, Ink, Meadow, Rain and Polaris.
- One program for Windows, macOS and Linux (X11 and Wayland with the layer shell).
- Stops behind windows, on the lock screen and while the display sleeps. One frame a minute on battery.
- Chooses the size of the drawn picture from the measured time of its frames.
- Saves stills of any size, a timed set for GNOME and a folder for Lively, Plash or a browser.
- Your own wallpaper from one `.wgsl` file, which changes while you edit it.
- A website with every wallpaper live, which shows the light of your hour from the first paint. It opens in English; Polish is at /pl/ and is remembered once you choose it.
