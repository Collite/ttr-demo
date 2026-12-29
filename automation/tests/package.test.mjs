// The automation package (`automation/automation.ttrm`) and the world it runs in (`automation/worlds/demo.ttrm`).
// Mocked/unit: parses `model/` + `automation/` as one project (project-harness.mjs) — what the automation service
// loads — and runs the toolchain's automation validator over it, with the stdlib the toolchain ships. No live DB.
// The toolchain is the one of toolchain.lock's [ttrp], not the model's: `just verify-automation` runs it.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { readFile, readdir } from 'node:fs/promises';
import { DatabaseSync } from 'node:sqlite';
import { loadHartlandProject, ACCEPTED_RESIDUAL_CODES, hartlandRoot } from './project-harness.mjs';

const tatrmanPackages = process.env.TATRMAN_PACKAGES ?? path.resolve(hartlandRoot, '../ttrp/packages');
const { validateWorldDocument, validateAutomationProject } = await import(path.join(tatrmanPackages, 'semantics/dist/index.js'));
const { loadAutomationStdlib } = await import(path.join(tatrmanPackages, 'semantics/dist/node-only.js'));

const automation = path.join(hartlandRoot, 'automation');
const pnpm = path.resolve(tatrmanPackages, '../node_modules/.pnpm');
const yamlPackage = (await readdir(pnpm)).filter((d) => /^js-yaml@4\./.test(d)).sort().at(-1);
assert.ok(yamlPackage, `the toolchain has js-yaml 4 (${pnpm})`);
const yaml = await import(path.join(pnpm, yamlPackage, 'node_modules/js-yaml/dist/js-yaml.mjs'));
const golden = async (file) => (yaml.load ?? yaml.default.load)(await readFile(path.join(automation, file), 'utf8')).cases;

const project = await loadHartlandProject({ roots: ['model', 'automation'] });
const modelOnly = await loadHartlandProject();
const stdlib = await loadAutomationStdlib();

const own = (p) => [...p.asts].filter(([uri]) => !uri.startsWith('stock://'));
const docsOf = (p) => own(p).map(([, ast]) => ast);
const defs = docsOf(project).flatMap((d) => d.definitions ?? []);
const ofKind = (kind) => new Map(defs.filter((d) => d.kind === kind).map((d) => [d.name, d]));
const entry = (def, key) => (def.entries ?? []).find((e) => e.key === key)?.value;

/** An automation value in the source's spelling (enough for the contract's comparisons). */
function render(v) {
  if (!v) return undefined;
  switch (v.kind) {
    case 'id': return v.path;
    case 'string': case 'tripleString': return v.value;
    case 'number': return v.raw ?? String(v.value);
    case 'bool': return String(v.value);
    case 'star': return '*';
    case 'duration': return `${v.amount} ${v.unit}`;
    case 'tagged': return `${v.tag} "${v.value}"`;
    case 'autoList': case 'list': return `[${v.items.map(render).join(', ')}]`;
    case 'autoObject': return `{ ${v.entries.map((e) => `${e.key}: ${render(e.value)}`).join(', ')} }`;
    default: return `<${v.kind}>`;
  }
}
const objectOf = (v) => Object.fromEntries((v?.entries ?? []).map((e) => [e.key, render(e.value)]));

// ── the project loads clean ─────────────────────────────────────────────────────────────────────────────────────
test('model/ + automation/ parse, resolve and lint with nothing outside the accepted residuals', () => {
  const parseErrors = [...project.parseErrorsByFile].filter(([, e]) => e.length).map(([f, e]) => `${f}: ${e[0].message}`);
  assert.deepEqual(parseErrors, []);
  const offenders = [];
  for (const [file, codes] of project.diagnosticsByFile) {
    if (!file.startsWith('automation/')) continue;
    for (const code of codes) if (code === 'ttr/unresolved-reference' || !ACCEPTED_RESIDUAL_CODES.has(code)) offenders.push(`${file}: ${code}`);
  }
  assert.deepEqual(offenders, []);
});

test('the automation validator (with the toolchain\'s stdlib) finds nothing', () => {
  const diags = validateAutomationProject(docsOf(project), { stdlib });
  // A workflow stands in a `.ttrp` document, which this validator does not read: it says so for each one it meets in the
  // world. `ttrp check` reads both and refuses a name that no document writes.
  assert.deepEqual(diags.filter((d) => d.code !== 'ttr/automation-workflow-by-name').map((d) => `${d.severity} ${d.code}: ${d.message}`), []);
});

// The automation service refuses a commit in which no file declares `model automation`: its tables need the toolchain's
// `obligation` and `state_history`, which are loaded only beside such a file.
test('automation/automation.ttrm declares `model automation`, and holds the parameters and roles', () => {
  const ast = own(project).find(([uri]) => uri.endsWith('/automation/automation.ttrm'))?.[1];
  assert.equal(ast?.modelDirective?.modelCode, 'automation');
  assert.deepEqual([...new Set(ast.definitions.map((d) => d.kind))].sort(), ['parameter', 'role']);
  for (const kind of ['parameter', 'role']) assert.equal(ofKind(kind).size, ast.definitions.filter((d) => d.kind === kind).length, `every ${kind} stands there`);
});

// A piece is shown and changed by its file, so each stands alone in one that has its name.
test('a query, an operation, an LLM call and a closed list stand each in a file of their own name', async () => {
  const pieces = own(project).filter(([uri]) => uri.includes('/automation/')).flatMap(([uri, ast]) =>
    ast.definitions.filter((d) => ['query', 'operation', 'llm_call', 'closed_list'].includes(d.kind)).map((d) => [d.name, path.basename(uri, '.ttrm')]));
  assert.deepEqual(pieces.map(([n]) => n).sort(), ['order_block_of_order', 'order_remark_type', 'order_remark_types', 'read_order_block', 'release_order_block']);
  for (const [name, file] of pieces) assert.equal(file, name);
  for (const [dir, word] of [['rules', 'rules'], ['workflows', 'workflow']]) {
    for (const file of (await readdir(path.join(automation, dir))).filter((f) => f.endsWith('.ttrp'))) {
      const text = await readFile(path.join(automation, dir, file), 'utf8');
      assert.deepEqual([...text.matchAll(new RegExp(`^${word} (\\w+)`, 'gm'))].map((m) => m[1]), [file.replace('.ttrp', '')], `${dir}/${file}`);
    }
  }
});

// The veles view. veles and the lexicon build read `model/` alone; the lexicon build refuses a model that does not
// load, and veles would carry every unresolved automation reference as a load error. The world and package
// remain in `automation/`, independently of any lifecycle definitions in the replacement model.
test('`model/` alone (what veles and the lexicon build read) holds no automation file and validates clean', () => {
  const stray = own(modelOnly).filter(([, ast]) => ['automation', 'world'].includes(ast.modelDirective?.modelCode)).map(([uri]) => uri);
  assert.deepEqual(stray, []);
  const diags = validateAutomationProject(docsOf(modelOnly), { stdlib });
  assert.deepEqual(diags.map((d) => `${d.code}: ${d.message}`), []);
});

// ── the package ─────────────────────────────────────────────────────────────────────────────────────────────────
// parameter → [type, value]: the retained automation contract.
const PARAMETERS = {
  tolerance: ['decimal', '0.01'],
  return_window: ['days', '30'],
  abuse_share: ['decimal', '0.40'],
  small_value: ['decimal', '15'],
  invoice_tolerance: ['decimal', '100.00'],
};

test('the parameters, their types and values', () => {
  const got = Object.fromEntries([...ofKind('parameter')].map(([n, p]) => [n, [p.type?.typeName ?? p.type?.name, render(entry(p, 'value'))]]));
  assert.deepEqual(got, PARAMETERS);
});

test('every parameter carries a label in English and Czech', () => {
  for (const [name, p] of ofKind('parameter')) {
    const l = p.label?.entries ?? {};
    assert.ok(l.en && l.cs, `parameter ${name}: label { en, cs }`);
  }
});

test('the role resolves to its Keycloak group', () => {
  const got = Object.fromEntries([...ofKind('role')].map(([n, r]) => [n, [entry(r, 'resolve')?.tag, entry(r, 'resolve')?.value]]));
  assert.deepEqual(got, { ops: ['keycloak_group', 'hartland-ops'] });
});

// ── the world ───────────────────────────────────────────────────────────────────────────────────────────────────
const worlds = own(project).filter(([, ast]) => ast.modelDirective?.modelCode === 'world')
  .flatMap(([uri, ast]) => (ast.definitions ?? []).filter((d) => d.kind === 'world').map((w) => ({ uri, ast, w, qname: `${ast.packageDecl?.name}.${w.name}` })));

test('`hartland.worlds.demo` is the one world; it lives in automation/worlds/ beside the package', () => {
  assert.deepEqual(worlds.map((x) => x.qname), ['hartland.worlds.demo']);
  assert.equal(path.relative(hartlandRoot, worlds[0].uri.replace('file://', '')), 'automation/worlds/demo.ttrm');
});

// engine → type; storage → [type, via, hosts, staging]. The engine's name is the credential name (`TTR_CONN_ERP`,
// `TTR_CONN_AUTOMATION`), so the names are part of the contract.
test('the engines and storages', () => {
  const { w } = worlds[0];
  assert.deepEqual(Object.fromEntries(w.engines.map((e) => [e.name, e.type])), { erp: 'postgres', automation: 'postgres' });
  assert.deepEqual(
    Object.fromEntries(w.storages.map((s) => [s.name, [s.type, s.via, s.hosts, s.staging === true]])),
    { erp_db: ['postgres', 'erp', ['hartland'], false], automation_db: ['postgres', 'automation', [], false], stage: ['local_dir', undefined, [], true] },
  );
});

test('the world validates clean against the project\'s packages (one staging, known hosts)', () => {
  const known = new Set(docsOf(project).map((d) => d.packageDecl?.name).filter(Boolean));
  assert.ok(known.has('hartland'), 'the control: the project declares package hartland');
  assert.deepEqual(validateWorldDocument(worlds[0].ast, known).map((d) => `${d.code}: ${d.message}`), []);
});

// The ledger remains writable; ERP writes require a separately approved contract.
test('ERP has no writable manifest and the automation ledger retains its writable list', () => {
  const writable = Object.fromEntries(worlds[0].w.storages.filter((s) => s.manifest?.writable).map((s) => [s.name, render(s.manifest.writable)]));
  assert.deepEqual(writable, {
    automation_db: '[obligation, state_history, *_verdict, *_verdict_detail, *_verdict_current, approvals]',
  });
});

test('three identities and three executors with engine egress', () => {
  const { w } = worlds[0];
  assert.deepEqual(w.identities.map((i) => [i.name, render(entry(i, 'principal')), render(entry(i, 'credential'))]), [
    ['automation_decider', 'svc-hartland-automation', 'TTR_CONN_AUTOMATION_DECIDER'],
    ['process_engine', 'process-engine', 'TTR_CONN_PROCESS_ENGINE'],
    ['marketa', 'persona-marketa', 'TTR_CONN_PERSONA_MARKETA'],
  ]);
  assert.deepEqual(Object.fromEntries(w.executors.map((e) => [e.name, e.extends])), { engine: 'process_engine', n8n: 'n8n_l1', py: 'python_client' });
  assert.equal(render(w.executors.find((e) => e.name === 'n8n').manifest.connection), 'n8n_hartland');
  const engine = w.executors.find((e) => e.name === 'engine').manifest;
  assert.deepEqual(['url', 'egress_url', 'connection'].map((k) => render(engine[k])), [
    'http://process-engine.process-engine.svc/engine-rest', 'http://process-engine-egress.process-engine.svc/automation', 'engine_bp_dsk',
  ]);
});

test('one client that polls, two grants and one deployment, all for the one workflow', () => {
  const { w } = worlds[0];
  const said = (d) => Object.fromEntries((d.entries ?? []).map((e) => [e.key, render(e.value)]));
  assert.deepEqual(w.clients.map((c) => [c.name, said(c)]), [['process_engine_client', { keycloak_client: 'process-engine', delivery: 'poll' }]]);
  assert.deepEqual(w.grants.map(said), [
    { who: 'role.ops', workflow: 'release_blocked_order', as: 'identity.automation_decider' },
    { who: 'identity.process_engine', workflow: 'release_blocked_order', as: 'identity.automation_decider' },
  ]);
  assert.deepEqual(w.deployments.map((d) => [d.name, said(d)]), [['release_blocked_order',
    { workflow: 'release_blocked_order', run_as: 'identity.automation_decider', user: 'gates_writes', deadline: '10 minutes' }]]);
  assert.deepEqual(w.processes ?? [], []);
});

// ── the write ───────────────────────────────────────────────────────────────────────────────────────────────────
test('the release has a key, and every code of the procedure has its meaning', async () => {
  const release = ofKind('operation').get('release_order_block');
  assert.equal(render(entry(release, 'procedure')), 'hartland.release_order_block');
  assert.equal(render(entry(release, 'write')), 'true');
  assert.equal(render(entry(release, 'idempotency')), 'action_id');
  const procedure = await readFile(path.join(hartlandRoot, 'data/order-release/30-procedure.sql'), 'utf8');
  const codes = [...procedure.matchAll(/^--\s+(\d)  \S/gm)].map((m) => m[1]);
  assert.ok(codes.length > 1, 'the control: the procedure says its codes');
  const returns = objectOf(entry(release, 'returns'));
  assert.deepEqual(Object.keys(returns), codes);
  assert.equal(returns[0], 'done');
  for (const code of codes.slice(1)) assert.match(returns[code], /^refused "/);
});

// `ttrp test` skips a file without `rules:` and says so in one line only.
test('every rule set has its golden cases', async () => {
  const rules = (await readdir(path.join(automation, 'rules'))).filter((f) => f.endsWith('.ttrp')).map((f) => f.replace('.ttrp', ''));
  for (const name of rules) {
    const text = await readFile(path.join(automation, 'rules/tests', `${name}.yaml`), 'utf8');
    assert.match(text, new RegExp(`^rules: ${name}$`, 'm'));
    assert.ok((await golden(`rules/tests/${name}.yaml`)).length > 0, name);
  }
});

// ── the typing of a remark ──────────────────────────────────────────────────────────────────────────────────────
const types = [...(entry(ofKind('closed_list').get('order_remark_types'), 'items')?.entries ?? []).map((e) => e.key), 'unknown'];

test('the prompt explains every type to the model, and the rules read every one of them', async () => {
  const prompt = render(entry(ofKind('llm_call').get('order_remark_type'), 'prompt'));
  const explained = [...prompt.matchAll(/^(\w+): /gm)].map((m) => m[1]);
  assert.deepEqual(explained.sort(), [...types].sort());
  const rules = await readFile(path.join(automation, 'rules/comment_block.ttrp'), 'utf8');
  for (const type of types) assert.ok(rules.includes(`"${type}"`), `rules/comment_block.ttrp reads ${type}`);
});

test('the golden remarks hold every text of the data, each once, with a type that exists', async () => {
  const cases = await golden('llm/tests/order_remark_type.yaml');
  const rows = await readFile(path.join(hartlandRoot, 'data/order-release/20-rows.sql'), 'utf8');
  const texts = [...rows.matchAll(/^ {4}\(\d, \d, '((?:[^']|'')*)'\)/gm)].map((m) => m[1].replaceAll("''", "'"));
  assert.equal(texts.length, 20, 'the control: the texts of the data are read');
  const remarks = cases.map((c) => c.remark);
  assert.deepEqual(texts.filter((t) => !remarks.includes(t)), []);
  assert.equal(new Set(remarks).size, remarks.length);
  for (const c of cases) assert.ok(types.includes(c.remark_type), `${c.remark}: ${c.remark_type}`);
  assert.deepEqual(types.filter((t) => !cases.some((c) => c.remark_type === t)), [], 'every type has a remark');
});

// ── what the caller is told ─────────────────────────────────────────────────────────────────────────────────────
// `ttrp test` runs rule sets only, so the two expressions of the workflow are run here as the compiler wrote them.
test('format_release: every golden case, over the compiled expressions', async () => {
  const bundles = process.env.AUTOMATION_BUNDLES;
  assert.ok(bundles, 'AUTOMATION_BUNDLES names the output of `ttrp build` (`just verify-automation` sets it)');
  const { workflow } = JSON.parse(await readFile(path.join(bundles, 'format_release.bundle/manifest.json'), 'utf8'));
  const lets = workflow.steps.filter((s) => s.kind === 'let');
  assert.deepEqual(lets.map((s) => s.name), ['outcome', 'message']);
  const db = new DatabaseSync(':memory:');
  const cases = await golden('workflows/tests/format_release.yaml');
  for (const c of cases) {
    const got = Object.fromEntries(lets.map((s) => {
      const values = Object.fromEntries(Object.entries(s.in).map(([n, { ref }]) => [n, c.inputs[ref.replace('request.', '')] ?? null]));
      return [s.name, db.prepare(`SELECT ${s.expr} AS v`).get(values).v];
    }));
    assert.deepEqual(got, c.expect, c.name);
  }
  const words = [...lets[0].expr.matchAll(/(?:THEN|ELSE) '([^']*)'/g)].map((m) => m[1]);
  assert.deepEqual([...new Set(words)].filter((w) => !cases.some((c) => c.expect.outcome === w)), [], 'every outcome has a case');
});
