// Stage 2.6 T6.3/T6.4 — both Shems assemble (parse, prompts mounted, register against
// area hartland), visibility contrast (CFO-only finance Shem, disjoint from the main
// Shem's role). Mocked/unit: no live Keycloak/kantheon assembly — checks the YAML
// contract this repo owns. Uses js-yaml borrowed from the sibling tatrman checkout's
// node_modules (a transitive dependency there, not a declared one — documented fragility,
// same spirit as borrowing @tatrman/parser elsewhere in these suites).
// Run: node --test agents/tests/shems.test.mjs (from the hartland repo root).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const hartlandRoot = path.resolve(here, '../..');
const yamlModulePath = path.resolve(
  hartlandRoot,
  '../tatrman/node_modules/.pnpm/js-yaml@4.1.1/node_modules/js-yaml/dist/js-yaml.mjs',
);
const yaml = await import(yamlModulePath);

async function loadYaml(relPath) {
  const content = await readFile(path.join(hartlandRoot, relPath), 'utf-8');
  return yaml.load(content);
}

async function dirNonEmpty(relPath) {
  try {
    const entries = await readdir(path.join(hartlandRoot, relPath));
    return entries.filter((e) => !e.startsWith('.')).length > 0;
  } catch {
    return false;
  }
}

const agentDef = await loadYaml('agents/hartland.yaml');
const mainShem = await loadYaml('agents/golem/shems/golem-hartland/shem.yaml');
const financeShem = await loadYaml('agents/golem/shems/golem-hartland-finance/shem.yaml');
const pilotCases = JSON.parse(await readFile(path.join(hartlandRoot, 'scripts/fixtures/hartland-pilot-cases.cs.json'), 'utf-8'));

test('T6.a — the Hartland agent registers the test Shem with its declared area', () => {
  assert.equal(agentDef.apiVersion, 'agents.kantheon/v1');
  assert.equal(agentDef.kind, 'golem');
  assert.equal(agentDef.id, 'hartland');
  assert.equal(agentDef.enabled, true);
  assert.deepEqual(agentDef.environments, ['test']);
  assert.ok(agentDef.label?.length > 0 && agentDef.label.length <= 40, 'label must be 1-40 chars');
  assert.ok(!agentDef.label.includes("'"), "label must not contain a single quote (env.js passthrough)");
  assert.deepEqual(agentDef.shem.areas, ['hartland']);
  assert.equal(mainShem.source.id, agentDef.id);
  assert.deepEqual(mainShem.source.areas, agentDef.shem.areas);
});

test('T6.b — both Shem overlays parse and reference the hartland agent def', () => {
  for (const shem of [mainShem, financeShem]) {
    assert.equal(shem.kind, 'golem-shem');
    assert.equal(shem.source.repo, 'hartland');
    assert.equal(shem.source.agentDef, 'agents/hartland.yaml');
    assert.deepEqual(shem.source.areas, ['hartland']);
  }
  assert.equal(mainShem.source.label, 'Hartland Analytics');
  assert.equal(financeShem.source.label, 'Hartland Finance');
});

test('T6.c — both Shems mount prompts/{en,cs}, non-empty', async () => {
  for (const shemDir of ['golem-hartland', 'golem-hartland-finance']) {
    for (const locale of ['en', 'cs']) {
      const has = await dirNonEmpty(`agents/golem/shems/${shemDir}/prompts/${locale}`);
      assert.ok(has, `agents/golem/shems/${shemDir}/prompts/${locale} is empty or missing`);
    }
  }
});

test('the Hartland ConfigMap names the runtime files the Shem can load', async () => {
  const bundle = 'agents/golem/shems/golem-hartland';
  const { configMapGenerator, generatorOptions } = await loadYaml(`${bundle}/kustomization.yaml`);
  const files = [
    'shem.yaml',
    'prompts-en-intent.yaml=prompts/en/intent.yaml',
    'prompts-cs-intent.yaml=prompts/cs/intent.yaml',
  ];
  assert.deepEqual(configMapGenerator, [{ name: 'golem-hartland-shem', files }]);
  assert.equal(generatorOptions.disableNameSuffixHash, true);
  for (const entry of files) {
    const source = entry.split('=').at(-1);
    assert.ok((await readFile(path.join(hartlandRoot, bundle, source), 'utf-8')).trim());
  }
});

test('T6.d — visibility contrast: the two Shems have disjoint visibility_roles (F-1 governance cameo)', () => {
  const mainRoles = new Set(mainShem.overlay.visibility_roles);
  const financeRoles = new Set(financeShem.overlay.visibility_roles);
  assert.deepEqual([...mainRoles], ['kantheon-area-hartland']);
  assert.deepEqual([...financeRoles], ['kantheon-role-finance']);
  const overlap = [...mainRoles].filter((r) => financeRoles.has(r));
  assert.deepEqual(overlap, [], `visibility_roles overlap: ${overlap.join(', ')} — finance Shem must be unroutable for the main role`);
});

test('T6.e — the two Czech Shem examples have pilot witnesses and Finance has no suggestions', () => {
  const examples = ['kvalita-26', 'kvalita-27'].map((id) => pilotCases.cases.find((entry) => entry.id === id));
  assert.ok(examples.every((entry) => entry?.source === 'chrudim' && entry.expected_rows?.length === 1));
  assert.deepEqual(mainShem.overlay.example_questions.cs, examples.map((entry) => entry.question.cs));
  assert.ok(mainShem.overlay.counter_examples.cs.length > 0);
  for (const field of ['example_questions', 'counter_examples']) {
    assert.deepEqual(mainShem.overlay[field].en, []);
    assert.deepEqual(financeShem.overlay[field].cs, []);
    assert.deepEqual(financeShem.overlay[field].en, []);
  }
});

test('the synthetic pilot cases preserve the authored Czech questions and SQL sources', async () => {
  const draft = await loadYaml('agents/golem/shems/golem-hartland/questions.cs.yaml.wip');
  assert.equal(pilotCases.scope, 'synthetic-pilot-2024-2025');
  assert.deepEqual(pilotCases.cases.map((entry) => ({
    id: entry.id,
    text: entry.question.cs,
    source: pilotCases.sources[entry.source].sql,
  })), draft.otazky.map((entry) => ({ id: entry.id, text: entry.text, source: entry.zdroj_ukazky })));
});

// Deployment and routing must close Finance independently of this content check.
test('T6.f — finance declares no preferred queries', () => {
  assert.deepEqual(financeShem.overlay.preferred_query_subset, []);
});

test('T6.g — no profit/margin anywhere in either Shem overlay (D-6a)', () => {
  const BANNED = ['profit', 'margin'];
  for (const shem of [mainShem, financeShem]) {
    const text = JSON.stringify(shem).toLowerCase();
    for (const token of BANNED) {
      // "profit margin isn't modeled" counter_examples are ALLOWED to mention the
      // words (they're the deliberate gap-ammo) — only fail if the token appears
      // OUTSIDE the counter_examples block.
      const withoutCounters = JSON.stringify({ ...shem, overlay: { ...shem.overlay, counter_examples: undefined } }).toLowerCase();
      assert.ok(!withoutCounters.includes(token), `'${token}' found outside counter_examples in ${shem.source.label}`);
    }
  }
});
