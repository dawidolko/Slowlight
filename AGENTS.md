# Slowlight

Light animated wallpapers for Windows, macOS and Linux. Rust, wgpu and one WGSL file for each wallpaper; the website runs the same shaders. Live at https://slowlight.dawidolko.pl/.

## Commands

- `cargo fmt --all`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace`
- `cargo run -p slowlight -- run --window`: one wallpaper in a window, the desktop stays as it is
- `cargo run -p slowlight-window -- window`: the gallery and the settings; it needs `slowlight` in the same folder
- `SLOWLIGHT_PICTURES=<folder> cargo test -p slowlight-window pictures_of_the_window`: pictures of the window without opening it
- `cargo run -p slowlight -- check wallpapers/dunes.wgsl`: header and shader of one file
- `cargo run -p slowlight-scenes -- site/src/generated`: JSON and GLSL that the website needs
- `node --test tests/*.test.mjs`: the clock of the website against the engine
- In `site/`: `npm ci`, `npm run stills -- ../target/release/slowlight --quick`, `npm run dev`, `npm run build`, `npm test`

## Where things are

- `wallpapers/*.wgsl`: one file is one wallpaper. `crates/scenes/build.rs` finds them; nothing else has to be registered.
- `shaders/`: functions that every wallpaper may call, and the last pass.
- `crates/scenes/`: reads headers, checks shaders, clock, palettes, GLSL for WebGL.
- `crates/app/`: the program. `policy.rs` decides whether to draw, `system/` and `wayland.rs` talk to the desktop.
- `crates/settings/`: the settings file, start with the session, and how the programs ask each other for something.
- `crates/window/`: the window and the icon, a program of its own. Texts in `words/en.toml` and `words/pl.toml`; `scenes.json` comes from `node .tools/window/data.mjs`.
- `web/`: the player for browsers, shared by the website and by `slowlight export web`.
- `site/`: Astro. Texts in `src/data/` and `src/content/`, always in English and Polish.

## Rules of this project

- `web/clock.js` mirrors `crates/scenes/src/clock.rs` and `palette.rs`. Change both; the test compares them.
- `docs/config.example.toml` has to equal the defaults in `config.rs`; a test compares them.
- No network code in the program, ever.
- Wallpapers are our own work. No shader or picture from other projects or Shadertoy.
- Publish only numbers that were measured, with the machine, the date and the command.
- A system counts as tested only when CI or a person started the program there and somebody looked at the picture.

<!-- standard:start -->
## Shared rules

The same in every repository of the owner. Their source is `standard/` in [dawidolko/dawidolko](https://github.com/dawidolko/dawidolko/tree/main/standard).

- Code, file names, commits and docs are in English. Visible texts live in the language files, with the same keys in every language, where the project has them.
- A source file opens with one block comment that says what it is for. No other comments unless the reason cannot be read from the code, and then as a block.
- Never invent a number, a review, a client or a source. An unknown value stays empty.
- Never commit a secret. Keys come from the environment.
- A change that a user can see updates `README.md`, `CHANGELOG.md` and the docs in the same commit.
- Interface: WCAG 2.2 AA, no sideways scroll at 320 px, reduced motion respected. Look at real pictures before calling it done (skill `ui-review`).
- Commits are short, in the imperative, and carry no trailers of tools.
- Skills for this repository: `new-wallpaper`, `release`, `repo-standard`, `ui-review`.
<!-- standard:end -->
