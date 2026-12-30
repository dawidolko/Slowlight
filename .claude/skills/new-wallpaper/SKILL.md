---
name: new-wallpaper
description: Adds or reviews a wallpaper of Slowlight - the idea, the file, renders at several hours and palettes, cost and texts for the website. Use for "new wallpaper", "add a scene", "review this shader".
---

# A new wallpaper

1. One sentence for the idea. It has to differ from the others in subject, structure and colour. No blobs, no purple and blue gradient, nothing copied.
2. `wallpapers/<id>.wgsl`: the header with three or four palettes, then `paint` and, if a large part changes only with the sun, `bake`.
3. `slowlight check wallpapers/<id>.wgsl`, then stills at 2560x1440 for the hours 8, 13, 19 and 23, in every palette. Look at them at full size: stair steps, bands, repeating tiles, noise that reads as dirt, strong contrast where icons are.
4. Motion: `slowlight run --window --wallpaper wallpapers/<id>.wgsl`. If the eye is drawn to it while reading, slow it down.
5. `slowlight measure wallpapers/<id>.wgsl`. The drawn size it settles at should be 0.55 or more on an integrated card.
6. Texts in `site/src/data/wallpapers.js`, English and Polish: title up to 60 characters, description 100 to 155.
7. The gallery table in `README.md` and a line in `CHANGELOG.md`.
