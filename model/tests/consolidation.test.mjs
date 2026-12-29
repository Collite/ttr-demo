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
  const expected = new Map([
    ['kvalita-26', 'chrudim'], ['kvalita-27', 'chrudim'],
    ['chrudim-prijemka', 'chrudim'], ['chrudim-pocitat-jednou', 'chrudim'],
    ['sezonnost', 'season'], ['tv-nabidky', 'tv'], ['navstevy', 'visits'],
    ['prodejny', 'stores'], ['zapujcky', 'loans'], ['promo-cile', 'targets'],
    ['zasoby', 'stock'], ['vratky', 'refunds'],
  ]);
  const entries = questions.split(/^  - id: /m).slice(1);
  assert.equal(entries.length, expected.size);
  for (const entry of entries) {
    const id = entry.split(/\r?\n/, 1)[0];
    assert.ok(expected.has(id), `Unknown or duplicate question: ${id}`);
    const paths = [...entry.matchAll(/^    zdroj_ukazky: (.+)$/gm)].map(match => match[1]);
    const source = `run-set/hartland/sql/${expected.get(id)}.sql`;
    assert.deepEqual(paths, [source], id);
    assert.ok(statSync(join(repoRoot, source)).isFile(), source);
    expected.delete(id);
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
