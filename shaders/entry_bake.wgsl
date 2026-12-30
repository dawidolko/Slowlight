/* Entry point of the baked layer, added only when the wallpaper has `bake`. */

@fragment
fn still_layer(in: Screen) -> @location(0) vec4f {
  return bake(plane(in.uv), in.uv);
}
