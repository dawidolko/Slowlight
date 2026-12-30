/*
 * Runs a Slowlight wallpaper in a web page: WebGPU first, WebGL2 as the second
 * choice, the same passes as the desktop engine (baked layer, reduced scene,
 * enlargement with dither). Without either it throws and the page keeps its still.
 */

import { PERIOD, FADE, earthRotation, hourOf, sun, tones } from './clock.js';

const FRAME_FLOATS = 40;
const BAKE_SECONDS = 60;

export function frameData(options, size, output, seconds) {
  const data = new Float32Array(FRAME_FLOATS);
  const light = sun(options.hour, options.sunrise, options.sunset);
  data.set([size[0], size[1], 1 / size[0], 1 / size[1]], 0);
  data.set([output[0], output[1], options.ratio, size[1] / output[1]], 4);
  data.set([seconds, options.hour, options.sidereal, 0], 8);
  data.set([light.x, light.elevation, light.day, light.dusk], 12);
  tones(options.palette, light).forEach((colour, i) => data.set([...colour, 1], 16 + i * 4));
  return data;
}

async function webgpu(canvas, wallpaper, shaders) {
  const adapter = await navigator.gpu?.requestAdapter({ powerPreference: 'low-power' });
  if (!adapter) return null;
  const timed = adapter.features.has('timestamp-query');
  const device = await adapter.requestDevice({ requiredFeatures: timed ? ['timestamp-query'] : [] });
  const context = canvas.getContext('webgpu');
  const format = navigator.gpu.getPreferredCanvasFormat();
  context.configure({ device, format, alphaMode: 'opaque' });
  const code = [shaders.lib, wallpaper.source, shaders.entry, wallpaper.bake ? shaders.bake : ''].join('\n');
  const module = device.createShaderModule({ code });
  const info = await module.getCompilationInfo();
  const errors = info.messages.filter((m) => m.type === 'error');
  if (errors.length) {
    const before = shaders.lib.split('\n').length;
    device.destroy();
    throw Object.assign(new Error(errors.map((m) => `line ${m.lineNum - before}: ${m.message}`).join('\n')), {
      name: 'ShaderError',
    });
  }
  const finish = device.createShaderModule({ code: shaders.present });
  const visibility = GPUShaderStage.FRAGMENT;
  const view = { binding: 1, visibility, texture: { sampleType: 'float' } };
  const sceneLayout = device.createBindGroupLayout({
    entries: [
      { binding: 0, visibility: visibility | GPUShaderStage.VERTEX, buffer: {} },
      view,
      { binding: 2, visibility, sampler: {} },
    ],
  });
  const finishLayout = device.createBindGroupLayout({
    entries: [
      { binding: 0, visibility, buffer: {} },
      view,
      { ...view, binding: 2 },
      { binding: 3, visibility, sampler: {} },
    ],
  });
  const pipeline = (bindGroupLayout, shader, entryPoint, target) =>
    device.createRenderPipelineAsync({
      layout: device.createPipelineLayout({ bindGroupLayouts: [bindGroupLayout] }),
      vertex: { module: shader, entryPoint: 'screen' },
      fragment: { module: shader, entryPoint, targets: [{ format: target }] },
    });
  const [scenePipeline, bakePipeline, finishPipeline] = await Promise.all([
    pipeline(sceneLayout, module, 'scene', 'rgb10a2unorm'),
    wallpaper.bake ? pipeline(sceneLayout, module, 'still_layer', 'rgba16float') : null,
    pipeline(finishLayout, finish, 'finish', format),
  ]);
  const sampler = device.createSampler({ magFilter: 'linear', minFilter: 'linear' });
  const uniform = (floats) =>
    device.createBuffer({ size: floats * 4, usage: GPUBufferUsage.UNIFORM | GPUBufferUsage.COPY_DST });
  const buffers = [uniform(FRAME_FLOATS), uniform(FRAME_FLOATS), uniform(8)];
  const texture = (size, target) =>
    device.createTexture({
      size,
      format: target,
      usage: GPUTextureUsage.RENDER_ATTACHMENT | GPUTextureUsage.TEXTURE_BINDING,
    });
  const empty = texture([1, 1], 'rgba16float');
  const clock = timed && {
    set: device.createQuerySet({ type: 'timestamp', count: 2 }),
    resolve: device.createBuffer({ size: 16, usage: GPUBufferUsage.QUERY_RESOLVE | GPUBufferUsage.COPY_SRC }),
    read: device.createBuffer({ size: 16, usage: GPUBufferUsage.COPY_DST | GPUBufferUsage.MAP_READ }),
    busy: false,
  };
  let targets = [];
  let still = null;
  const pass = (encoder, target, pipe, group, extra) => {
    const run = encoder.beginRenderPass({
      colorAttachments: [{ view: target.createView(), loadOp: 'clear', storeOp: 'store' }],
      ...extra,
    });
    run.setPipeline(pipe);
    run.setBindGroup(0, group);
    run.draw(3);
    run.end();
  };
  const sceneGroup = (buffer, layer) =>
    device.createBindGroup({
      layout: sceneLayout,
      entries: [
        { binding: 0, resource: { buffer } },
        { binding: 1, resource: layer.createView() },
        { binding: 2, resource: sampler },
      ],
    });
  return {
    name: 'WebGPU',
    lost: device.lost,
    resize(size) {
      [...targets, still].forEach((t) => t?.destroy());
      targets = [texture(size, 'rgb10a2unorm'), texture(size, 'rgb10a2unorm')];
      still = wallpaper.bake ? texture(size, 'rgba16float') : null;
    },
    draw(frames, present, rebake, onTime) {
      const encoder = device.createCommandEncoder();
      frames.forEach((data, i) => device.queue.writeBuffer(buffers[i], 0, data));
      device.queue.writeBuffer(buffers[2], 0, present);
      if (rebake && still) pass(encoder, still, bakePipeline, sceneGroup(buffers[0], empty));
      const measure = clock && !clock.busy && onTime;
      frames.forEach((_, i) =>
        pass(
          encoder,
          targets[i],
          scenePipeline,
          sceneGroup(buffers[i], still ?? empty),
          measure && i === 0 ? { timestampWrites: { querySet: clock.set, beginningOfPassWriteIndex: 0 } } : {},
        ),
      );
      const group = device.createBindGroup({
        layout: finishLayout,
        entries: [
          { binding: 0, resource: { buffer: buffers[2] } },
          { binding: 1, resource: targets[0].createView() },
          { binding: 2, resource: targets[1].createView() },
          { binding: 3, resource: sampler },
        ],
      });
      pass(
        encoder,
        context.getCurrentTexture(),
        finishPipeline,
        group,
        measure ? { timestampWrites: { querySet: clock.set, endOfPassWriteIndex: 1 } } : {},
      );
      if (measure) {
        encoder.resolveQuerySet(clock.set, 0, 2, clock.resolve, 0);
        encoder.copyBufferToBuffer(clock.resolve, 0, clock.read, 0, 16);
      }
      device.queue.submit([encoder.finish()]);
      if (measure) {
        clock.busy = true;
        clock.read
          .mapAsync(GPUMapMode.READ)
          .then(() => {
            const [from, to] = new BigUint64Array(clock.read.getMappedRange());
            clock.read.unmap();
            clock.busy = false;
            if (to > from) onTime(Number(to - from) / 1e6);
          })
          .catch(() => {});
      }
    },
    settled: () => device.queue.onSubmittedWorkDone(),
    destroy: () => device.destroy(),
  };
}

function webgl(canvas, wallpaper, shaders) {
  if (!wallpaper.glsl || !shaders.glsl) return null;
  const gl = canvas.getContext('webgl2', { alpha: false, antialias: false, depth: false, powerPreference: 'low-power' });
  if (!gl) return null;
  if (wallpaper.bake && !gl.getExtension('EXT_color_buffer_float') && !gl.getExtension('EXT_color_buffer_half_float'))
    return null;
  const program = ({ vertex, fragment, uniforms, textures }) => {
    const id = gl.createProgram();
    [
      [gl.VERTEX_SHADER, vertex],
      [gl.FRAGMENT_SHADER, fragment],
    ].forEach(([type, source]) => {
      const shader = gl.createShader(type);
      gl.shaderSource(shader, source);
      gl.compileShader(shader);
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS) && !gl.isContextLost())
        throw new Error(gl.getShaderInfoLog(shader));
      gl.attachShader(id, shader);
    });
    gl.linkProgram(id);
    if (!gl.getProgramParameter(id, gl.LINK_STATUS)) throw new Error(gl.getProgramInfoLog(id));
    gl.useProgram(id);
    uniforms.forEach((name) => {
      const index = gl.getUniformBlockIndex(id, name);
      if (index !== gl.INVALID_INDEX) gl.uniformBlockBinding(id, index, 0);
    });
    Object.entries(textures).forEach(([name, unit]) => gl.uniform1i(gl.getUniformLocation(id, name), unit));
    return id;
  };
  const scene = program(wallpaper.glsl.scene);
  const baking = wallpaper.bake ? program(wallpaper.glsl.bake) : null;
  const finish = program(shaders.glsl.present);
  const buffers = [0, 1, 2].map(() => gl.createBuffer());
  gl.bindVertexArray(gl.createVertexArray());
  const target = (size, half) => {
    const texture = gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, texture);
    gl.texStorage2D(gl.TEXTURE_2D, 1, half ? gl.RGBA16F : gl.RGB10_A2, size[0], size[1]);
    [gl.TEXTURE_MIN_FILTER, gl.TEXTURE_MAG_FILTER].forEach((k) => gl.texParameteri(gl.TEXTURE_2D, k, gl.LINEAR));
    [gl.TEXTURE_WRAP_S, gl.TEXTURE_WRAP_T].forEach((k) => gl.texParameteri(gl.TEXTURE_2D, k, gl.CLAMP_TO_EDGE));
    const framebuffer = gl.createFramebuffer();
    gl.bindFramebuffer(gl.FRAMEBUFFER, framebuffer);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0);
    return { texture, framebuffer, size };
  };
  let targets = [];
  let still = null;
  const drop = (t) => {
    if (!t) return;
    gl.deleteTexture(t.texture);
    gl.deleteFramebuffer(t.framebuffer);
  };
  const pass = (to, id, buffer, textures) => {
    gl.bindFramebuffer(gl.FRAMEBUFFER, to ? to.framebuffer : null);
    gl.viewport(0, 0, to ? to.size[0] : canvas.width, to ? to.size[1] : canvas.height);
    gl.useProgram(id);
    gl.bindBufferBase(gl.UNIFORM_BUFFER, 0, buffer);
    textures.forEach((t, unit) => {
      gl.activeTexture(gl.TEXTURE0 + unit);
      gl.bindTexture(gl.TEXTURE_2D, t?.texture ?? null);
    });
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  };
  const write = (i, data) => {
    gl.bindBuffer(gl.UNIFORM_BUFFER, buffers[i]);
    gl.bufferData(gl.UNIFORM_BUFFER, data, gl.DYNAMIC_DRAW);
  };
  return {
    name: 'WebGL2',
    lost: new Promise((resolve) => canvas.addEventListener('webglcontextlost', resolve, { once: true })),
    resize(size) {
      [...targets, still].forEach(drop);
      targets = [target(size, false), target(size, false)];
      still = wallpaper.bake ? target(size, true) : null;
    },
    draw(frames, present, rebake) {
      frames.forEach((data, i) => write(i, data));
      write(2, present);
      if (rebake && still) pass(still, baking, buffers[0], [null]);
      frames.forEach((_, i) => pass(targets[i], scene, buffers[i], [still]));
      pass(null, finish, buffers[2], [targets[0], frames.length > 1 ? targets[1] : targets[0]]);
    },
    settled: async () => gl.finish(),
    destroy: () => gl.getExtension('WEBGL_lose_context')?.loseContext(),
  };
}

/*
 * `wallpaper` is { source, bake, fps, palettes, glsl }, `shaders` holds the shared
 * parts. `settings` may give palette (index), hour, fps, scale, ratio, backend.
 */
export async function createPlayer(canvas, wallpaper, shaders, settings = {}) {
  const state = { palette: 0, hour: null, fps: wallpaper.fps ?? 24, scale: 0.75, ratio: 1, ...settings };
  let backend = null;
  if (state.backend !== 'webgl') backend = await webgpu(canvas, wallpaper, shaders);
  if (!backend && state.backend !== 'webgpu') backend = webgl(canvas, wallpaper, shaders);
  if (!backend) throw new Error('Neither WebGPU nor WebGL2 is available.');

  const stats = { backend: backend.name, frames: 0, fps: 0, cpu: 0, gpu: null, size: [0, 0] };
  let size = null;
  let bakedAt = null;
  let timer = 0;
  let request = 0;
  let running = false;
  let due = 0;
  let recent = [];

  const seconds = (date) =>
    state.seconds ?? (date.getHours() * 3600 + date.getMinutes() * 60 + date.getSeconds() + date.getMilliseconds() / 1000) % PERIOD;

  function draw() {
    const begun = performance.now();
    const output = [canvas.width, canvas.height];
    const wanted = output.map((side) => Math.max(8, Math.round(side * state.scale)));
    if (!size || wanted.some((side, i) => side !== size[i])) {
      size = wanted;
      stats.size = size;
      backend.resize(size);
      bakedAt = null;
    }
    const date = new Date();
    const options = {
      palette: wallpaper.palettes[state.palette] ?? wallpaper.palettes[0],
      hour: state.hour ?? hourOf(date),
      sidereal: state.sidereal ?? earthRotation(date),
      ratio: state.ratio,
      sunrise: state.sunrise,
      sunset: state.sunset,
    };
    const t = seconds(date);
    const frames = [frameData(options, size, output, t)];
    const blend = Math.max(0, (t - PERIOD + FADE) / FADE);
    if (blend > 0) frames.push(frameData(options, size, output, t - PERIOD));
    const enlarge = size[1] < output[1] ? 1 : 0;
    const present = new Float32Array([...size, 1 / size[0], 1 / size[1], blend, enlarge, 0, 0]);
    const key = `${state.palette}/${options.hour.toFixed(2)}`;
    const rebake = bakedAt === null || (bakedAt.key !== key && (state.hour !== null || begun - bakedAt.time > BAKE_SECONDS * 1000));
    if (rebake) bakedAt = { key, time: begun };
    backend.draw(frames, present, rebake, (ms) => {
      stats.gpu = stats.gpu === null ? ms : stats.gpu * 0.9 + ms * 0.1;
    });
    const now = performance.now();
    stats.cpu = stats.cpu * 0.9 + (now - begun) * 0.1;
    stats.frames += 1;
    recent = recent.filter((time) => now - time < 2000);
    recent.push(now);
    if (recent.length > 1) stats.fps = ((recent.length - 1) * 1000) / (now - recent[0]);
  }

  function loop() {
    if (!running) return;
    request = requestAnimationFrame((now) => {
      const step = 1000 / state.fps;
      if (now + 2 >= due) {
        due = Math.max(due + step, now);
        draw();
      }
      timer = setTimeout(loop, Math.max(0, due - performance.now() - 8));
    });
  }

  return {
    stats,
    lost: backend.lost,
    get running() {
      return running;
    },
    start() {
      if (running) return;
      running = true;
      due = performance.now();
      recent = [];
      loop();
    },
    stop() {
      running = false;
      cancelAnimationFrame(request);
      clearTimeout(timer);
    },
    async still() {
      draw();
      await backend.settled();
    },
    set(next) {
      Object.assign(state, next);
      if (!running) draw();
    },
    destroy() {
      this.stop();
      backend.destroy();
    },
  };
}
