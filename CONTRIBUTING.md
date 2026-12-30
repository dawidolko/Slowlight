# Contributing

The most welcome contribution is a wallpaper. It is one file.

## Add your own wallpaper

1. Copy `wallpapers/contours.wgsl`, the simplest one, to `wallpapers/<your-id>.wgsl`.
2. Change the header (title, summary, three or four palettes) and the function `paint`. Every function you can call is described in [the guide](https://slowlight.dawidolko.pl/write-your-own/), which also has a live editor.
3. See it: `cargo run -p slowlight -- run --window --wallpaper wallpapers/<your-id>.wgsl`. It changes each time you save the file.
4. Run `cargo test -p slowlight-scenes`. The tests find the new file by themselves.
5. Open a pull request with a still for the day and one for the night: `slowlight still <your-id> --hour 13`.

What we look at: is it calm, can icons be read on it, does it look right at 8, 13, 19 and 23 o'clock, and does `slowlight measure` keep the drawn size at 0.55 or more on an integrated graphics card. It has to be your own work. Shaders from Shadertoy or other projects cannot be accepted, also when changed.

## Report how it runs on your system

Most desktops in the "tested on" table of the README are still empty. Start it, and [tell us](https://github.com/dawidolko/Slowlight/issues/new?template=works_or_not.md) what you saw. That helps as much as code.

## Code

You need Rust 1.95 or newer. On Linux no extra packages are needed to build; to run it you need a Vulkan or OpenGL driver.

```bash
cargo fmt --all
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

A source file opens with one comment that says what it is for. Commits follow [Conventional Commits](https://www.conventionalcommits.org), in English and in the imperative. By contributing you agree that your work is published under the MIT licence.
