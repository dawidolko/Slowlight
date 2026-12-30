/*
 * Time, sun and colour rules in JavaScript. They mirror crates/engine/src/clock.rs
 * and palette.rs; tests/fixtures/clock.json holds the values both must return.
 */

export const PERIOD = 14400;
export const FADE = 12;
const TAU = Math.PI * 2;

const smooth = (a, b, x) => {
  const t = Math.min(1, Math.max(0, (x - a) / (b - a)));
  return t * t * (3 - 2 * t);
};

export function sun(hour, sunrise = 6.5, sunset = 20) {
  const length = sunset - sunrise;
  const up = hour >= sunrise && hour <= sunset;
  const part = up ? (hour - sunrise) / length : ((hour - sunset + 24) % 24) / (24 - length);
  const elevation = (up ? 1 : -1) * Math.sin(Math.PI * part);
  const day = smooth(0.1, 0.5, elevation);
  const night = smooth(0, 0.45, -elevation);
  return { x: -Math.cos(Math.PI * part), elevation, day, dusk: 1 - day - night, night };
}

export function hourOf(date) {
  return date.getHours() + date.getMinutes() / 60 + date.getSeconds() / 3600;
}

/* Earth rotation angle (IERS Conventions 2010, 5.15), so that stars turn at the real speed. */
export function earthRotation(date) {
  const days = date.getTime() / 86400000 - 10957.5;
  const turns = 0.779057273264 + 1.00273781191135448 * days;
  return (turns - Math.floor(turns)) * TAU;
}

function linear(hex) {
  const value = parseInt(hex.slice(1), 16);
  return [16, 8, 0].map((shift) => {
    const c = ((value >> shift) & 255) / 255;
    return c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
}

function toLab([r, g, b]) {
  const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return [
    0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s,
    1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
    0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s,
  ];
}

function fromLab([L, a, b]) {
  const l = (L + 0.3963377774 * a + 0.2158037573 * b) ** 3;
  const m = (L - 0.1055613458 * a - 0.0638541728 * b) ** 3;
  const s = (L - 0.0894841775 * a - 1.291485548 * b) ** 3;
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.707614701 * s,
  ].map((c) => Math.max(0, c));
}

export function tones(palette, light) {
  return palette.day.map((_, i) => {
    const day = toLab(linear(palette.day[i]));
    const dusk = toLab(linear(palette.dusk[i]));
    const night = toLab(linear(palette.night[i]));
    return fromLab(day.map((d, k) => d * light.day + dusk[k] * light.dusk + night[k] * light.night));
  });
}

/* Reads the header of a wallpaper: the lines after `---` in its first block comment. */
export function readHeader(source) {
  const comment = source.slice(source.indexOf('/*') + 2, source.indexOf('*/'));
  const text = comment.split(/^\s*---\s*$/m)[1];
  if (!text) throw new Error('The header needs a line with --- and settings under it.');
  const header = { palettes: [] };
  let target = header;
  text.split('\n').forEach((raw) => {
    const line = raw.trim();
    if (!line || line.startsWith('#')) return;
    if (line === '[[palette]]') {
      target = {};
      header.palettes.push(target);
      return;
    }
    const at = line.indexOf('=');
    if (at < 0) throw new Error(`Cannot read the header line "${line}".`);
    target[line.slice(0, at).trim()] = JSON.parse(line.slice(at + 1).trim());
  });
  if (!header.palettes.length) throw new Error('The header needs at least one [[palette]].');
  return header;
}
