/*
 * Last pass: enlarges the reduced frame with a Catmull-Rom filter, blends two
 * frames while the clock wraps, and adds one 8-bit step of noise so that slow
 * gradients do not break into bands.
 */

struct Present {
  source: vec4f,
  options: vec4f,
}

@group(0) @binding(0) var<uniform> present: Present;
@group(0) @binding(1) var picture: texture_2d<f32>;
@group(0) @binding(2) var other: texture_2d<f32>;
@group(0) @binding(3) var linear_sampler: sampler;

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

fn enlarged(uv: vec2f) -> vec3f {
  let place = uv * present.source.xy;
  let centre = floor(place - 0.5) + 0.5;
  let f = place - centre;
  let w0 = f * (-0.5 + f * (1.0 - 0.5 * f));
  let w1 = 1.0 + f * f * (-2.5 + 1.5 * f);
  let w2 = f * (0.5 + f * (2.0 - 1.5 * f));
  let w3 = f * f * (-0.5 + 0.5 * f);
  let w12 = w1 + w2;
  let t0 = (centre - 1.0) * present.source.zw;
  let t3 = (centre + 2.0) * present.source.zw;
  let t12 = (centre + w2 / w12) * present.source.zw;
  var sum = textureSampleLevel(picture, linear_sampler, t12, 0.0).rgb * w12.x * w12.y;
  sum += textureSampleLevel(picture, linear_sampler, vec2f(t12.x, t0.y), 0.0).rgb * w12.x * w0.y;
  sum += textureSampleLevel(picture, linear_sampler, vec2f(t0.x, t12.y), 0.0).rgb * w0.x * w12.y;
  sum += textureSampleLevel(picture, linear_sampler, vec2f(t3.x, t12.y), 0.0).rgb * w3.x * w12.y;
  sum += textureSampleLevel(picture, linear_sampler, vec2f(t12.x, t3.y), 0.0).rgb * w12.x * w3.y;
  let total = w12.x * w12.y + w12.x * w0.y + w0.x * w12.y + w3.x * w12.y + w12.x * w3.y;
  return clamp(sum / total, vec3f(0.0), vec3f(1.0));
}

fn grain(p: vec2f) -> f32 {
  return fract(52.9829189 * fract(dot(p, vec2f(0.06711056, 0.00583715))));
}

@fragment
fn finish(in: Screen) -> @location(0) vec4f {
  var colour: vec3f;
  if (present.options.y > 0.5) {
    colour = enlarged(in.uv);
  } else {
    colour = textureSampleLevel(picture, linear_sampler, in.uv, 0.0).rgb;
  }
  if (present.options.x > 0.0) {
    colour = mix(colour, textureSampleLevel(other, linear_sampler, in.uv, 0.0).rgb, present.options.x);
  }
  let p = floor(in.position.xy);
  let steps = vec3f(grain(p), grain(p + 47.0), grain(p + 113.0));
  return vec4f(colour + (steps - 0.5) / 255.0, 1.0);
}
