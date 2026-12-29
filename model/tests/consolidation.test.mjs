import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { zstdDecompressSync } from 'node:zlib';
import { join } from 'node:path';
import { test } from 'node:test';
import { contentId, differences, lexiconPin, modelFiles, readSnapshot, repoRoot, untar } from '../../scripts/cn-model-snapshot.mjs';

test('Czech vocabulary and the model snapshot describe the same active sources', () => {
  const sources = modelFiles();
  const names = [...sources.keys()];
  for (const layer of ['db', 'er', 'binding', 'md', 'cn', 'lexicon/cs']) {
    assert.ok(names.some(name => name.startsWith(layer + '/')), layer);
  }
  assert.ok(names.every(name => !name.includes('.wip') && !name.startsWith('lexicon/cs/members/history/')));
  assert.deepEqual(differences(readSnapshot(), sources), []);
  assert.equal(lexiconPin(), contentId(sources));
});

test('each proposed pilot question points to an existing Hartland SQL scene', () => {
  const questions = readFileSync(join(repoRoot, 'agents/golem/shems/golem-hartland/questions.cs.yaml.wip'), 'utf8');
  const ids = [...questions.matchAll(/^  - id: (.+)$/gm)].map(match => match[1]);
  const paths = [...questions.matchAll(/^    zdroj_ukazky: (.+)$/gm)].map(match => match[1]);
  assert.equal(new Set(ids).size, 10);
  assert.equal(ids.length, paths.length);
  for (const path of paths) {
    assert.match(path, /^run-set\/hartland\/sql\/[\w-]+\.sql$/);
    assert.ok(statSync(join(repoRoot, path)).isFile(), path);
  }
});

test('observation sources and artifacts omit known scoring constructs, including in drafts and comments', () => {
  // A suffix controls discovery, not visibility of published text.
  const markers = /\b(?:pinned_product_managers|disciplined|undisciplined|s[1-6]\.yaml)\b|\b(?:curve|expected|pinned)\s*\(|with the story on|before any premium factor/i;
  const check = (name, data) => assert.ok(!markers.test(data.toString('utf8')), name);
  for (const dir of ['model', 'agents']) {
    const root = join(repoRoot, dir);
    for (const name of readdirSync(root, { recursive: true })) {
      if (/\.(?:ttrm?|ya?ml|md|wip)$/.test(name)) check(name, readFileSync(join(root, name)));
    }
  }
  for (const name of ['model', 'lexicon']) {
    const compressed = readFileSync(join(repoRoot, 'generated', name + '.tar.zst'));
    for (const [file, bytes] of untar(zstdDecompressSync(compressed))) check(file, bytes);
  }
  check('packages', readFileSync(join(repoRoot, 'generated/resolved-packages.json')));
});
