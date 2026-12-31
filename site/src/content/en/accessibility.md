---
title: Accessibility of the Slowlight website and program
description: How Slowlight works without a mouse, without motion and with larger text, what is tested, and what does not work well yet.
heading: Accessibility
---

The website is made for WCAG 2.2 level AA. An automatic check (axe-core) reads every page in a light and in a dark theme before each deploy, and the deploy stops if it finds something. Automatic checks find only a part of all problems, so tell us about the rest.

## Without motion

- Every wallpaper on this website has a pause button.
- If your system asks for reduced motion, you see stills, and nothing starts by itself.
- "Stop animations" in the accessibility panel does the same for this website only.
- On the desktop, `still = true` in the settings file (or `slowlight run --still` for one run) leaves only the slow change of the light.

No wallpaper flashes. The beam of Beacon and the lights of Rain move slowly on purpose.

## Without a mouse

- Everything works from the keyboard, and the focus is always visible.
- On the page of a wallpaper the left and right arrow keys go to its neighbours.
- "Skip to content" is the first link of each page.

## Larger text and other colours

The button with a moon or a sun in the header switches between the light and the dark theme. Until you use it, the website follows your system.

The round button at the bottom left opens the accessibility panel. It changes the size of the text, the contrast and the font, and underlines links. Your choice stays on this device. The panel is a convenience; the pages have to work without it.

Pages fit a screen that is 320 pixels wide without scrolling sideways.

## Known weak points

- A wallpaper is a picture. Its text alternative says what it shows, not what moves at this moment.
- The editor for your own wallpaper reports mistakes as text, but the result can only be seen.
- The program has no window with settings yet, only commands and a text file.

## Tell us

If something does not work for you, [open an issue](https://github.com/dawidolko/Slowlight/issues/new) and say which page and which browser or assistive technology it was.
