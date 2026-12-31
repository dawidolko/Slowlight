/* A small server for the built site and the browser that the browser tests share. */
import { readFileSync, statSync } from 'node:fs'
import { createServer } from 'node:http'
import { extname, resolve, sep } from 'node:path'
import { chromium } from 'playwright-core'

export const dist = new URL('../dist/', import.meta.url).pathname
const types = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.webmanifest': 'application/manifest+json',
  '.webp': 'image/webp',
  '.jpg': 'image/jpeg',
  '.woff2': 'font/woff2',
}

/* The file behind an address, or the status to answer with when there is none that may be read. */
export function locate(address, folder = dist) {
  let path
  try {
    path = decodeURIComponent(address.split(/[?#]/)[0])
  } catch {
    return 400
  }
  if (!path.startsWith('/') || path.includes('\0')) return 400
  const file = resolve(folder, `.${path.endsWith('/') ? `${path}index.html` : path}`)
  if (!file.startsWith(resolve(folder) + sep)) return 403
  return statSync(file, { throwIfNoEntry: false })?.isFile() ? file : 404
}

export async function serve() {
  const server = createServer((request, answer) => {
    const file = locate(request.url)
    if (typeof file === 'number') return answer.writeHead(file).end()
    answer.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream', 'cache-control': 'max-age=600' })
    return answer.end(readFileSync(file))
  })
  await new Promise((ready) => server.listen(0, '127.0.0.1', ready))
  return { base: `http://127.0.0.1:${server.address().port}`, close: () => server.close() }
}

export const launch = () =>
  chromium.launch({
    ...(process.env.CHROME ? { executablePath: process.env.CHROME } : { channel: 'chrome' }),
    args: process.platform === 'darwin' ? ['--enable-unsafe-webgpu', '--use-angle=metal'] : ['--use-angle=swiftshader', '--enable-unsafe-swiftshader'],
  })
