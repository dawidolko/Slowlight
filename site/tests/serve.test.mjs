/* The small test server must never read a file outside its folder. */
import assert from 'node:assert/strict'
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { test } from 'node:test'
import { locate } from './serve.mjs'

test('only files inside the folder are served', () => {
  const root = mkdtempSync(join(tmpdir(), 'slowlight-serve-'))
  const folder = join(root, 'dist')
  mkdirSync(folder)
  mkdirSync(join(root, 'dist-other'))
  writeFileSync(join(folder, 'index.html'), 'home')
  writeFileSync(join(root, 'secret.txt'), 'secret')
  writeFileSync(join(root, 'dist-other', 'secret.txt'), 'secret')
  try {
    assert.equal(locate('/', folder), join(folder, 'index.html'))
    assert.equal(locate('/index.html?a=1', folder), join(folder, 'index.html'))
    for (const path of ['/../secret.txt', '/%2e%2e/secret.txt', '/..%2fsecret.txt', '/a/../../secret.txt', '/../dist-other/secret.txt'])
      assert.equal(locate(path, folder), 403, path)
    assert.equal(locate('/%', folder), 400)
    assert.equal(locate('/%00', folder), 400)
    assert.equal(locate('secret.txt', folder), 400)
    assert.equal(locate('/missing', folder), 404)
  } finally {
    rmSync(root, { recursive: true })
  }
})
