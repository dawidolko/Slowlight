/* Fails the build when a real run drew nothing, or did not stop while its screen was covered. */
import { readFileSync } from 'node:fs'

for (const path of process.argv.slice(2)) {
  const report = JSON.parse(readFileSync(path, 'utf8'))
  const [first] = report.screens
  if (!report.screens.length) throw new Error(`${path}: no screen`)
  for (const screen of report.screens) {
    if (screen.frames < 20) throw new Error(`${path}: ${screen.name} drew only ${screen.frames} frames`)
  }
  const rest = Math.max(...report.screens.map((screen) => screen.stopped_seconds))
  if (rest < 5 || rest > 25) throw new Error(`${path}: covered for about 12 s, stopped for ${rest} s`)
  console.log(`${path}: ${first.frames} frames on ${report.graphics}, stopped for ${rest.toFixed(1)} s`)
}
