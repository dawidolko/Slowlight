/*
 * Entry points put behind a wallpaper. A wallpaper supplies `paint`, and may
 * supply `bake` for the part of the picture that does not move.
 */

struct Screen {
  @builtin(position) position: vec4f,
  @location(0) uv: vec2f,
}

@vertex
fn screen(@builtin(vertex_index) index: u32) -> Screen {
  let corner = vec2f(f32((index << 1u) & 2u), f32(index & 2u));
  var out: Screen;
  out.position = vec4f(corner * vec2f(2.0, -2.0) + vec2f(-1.0, 1.0), 0.0, 1.0);
  out.uv = corner;
  return out;
}

fn plane(uv: vec2f) -> vec2f {
  return vec2f((uv.x * 2.0 - 1.0) * aspect(), 1.0 - uv.y * 2.0);
}

@fragment
fn scene(in: Screen) -> @location(0) vec4f {
  return vec4f(to_srgb(shoulder(paint(plane(in.uv), in.uv))), 1.0);
}
