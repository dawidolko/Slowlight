/*
 * Page of an exported wallpaper: fills the window, stops when the page is hidden
 * and answers the settings panel of Lively Wallpaper. A still stays behind it.
 */

import { createPlayer } from './player.js';

const data = JSON.parse(document.getElementById('slowlight').textContent);
const settings = { palette: data.palette, fps: data.wallpaper.fps, scale: 0.75 };
let player = null;
let paused = false;

function fit(canvas) {
  const ratio = Math.min(devicePixelRatio || 1, 2);
  canvas.width = Math.round(innerWidth * ratio);
  canvas.height = Math.round(innerHeight * ratio);
  return ratio;
}

function follow() {
  if (!player) return;
  if (paused || document.hidden || matchMedia('(prefers-reduced-motion: reduce)').matches) player.stop();
  else player.start();
}

window.livelyPropertyListener = (name, value) => {
  if (name === 'palette') settings.palette = Number(value);
  if (name === 'fps') settings.fps = Number(value);
  if (name === 'scale') settings.scale = Number(value) / 100;
  player?.set(settings);
};

window.livelyWallpaperPlaybackChanged = (state) => {
  paused = JSON.parse(state).IsPaused;
  follow();
};

const canvas = document.querySelector('canvas');
const ratio = fit(canvas);
createPlayer(canvas, data.wallpaper, data.shaders, { ...settings, ratio }).then(async (made) => {
  player = made;
  await player.still();
  canvas.hidden = false;
  addEventListener('resize', () => player.set({ ratio: fit(canvas) }));
  document.addEventListener('visibilitychange', follow);
  follow();
});
