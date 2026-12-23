// The automation package (`automation/automation.ttrm`) and the world it runs in (`automation/worlds/demo.ttrm`).
// Mocked/unit: parses `model/` + `automation/` as one project (project-harness.mjs) — what the automation service
// loads — and runs the toolchain's automation validator over it, with the stdlib the toolchain ships. No live DB.
// Run: node --test automation/tests/package.test.mjs (from the hartland repo root).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import { loadHartlandProject, ACCEPTED_RESIDUAL_CODES, hartlandRoot } from '../../model/tests/project-harness.mjs';

const tatrmanPackages = process.env.TATRMAN_PACKAGES ?? path.resolve(hartlandRoot, '../tatrman/packages');
const { validateWorldDocument, validateAutomationProject } = await import(path.join(tatrmanPackages, 'semantics/dist/index.js'));
const { loadAutomationStdlib } = await import(path.join(tatrmanPackages, 'semantics/dist/node-only.js'));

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
    case 'string': return v.value;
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
  assert.deepEqual(diags.map((d) => `${d.severity} ${d.code}: ${d.message}`), []);
});

// The automation service refuses a commit in which no file declares `model automation`: its tables need the toolchain's
// `obligation` and `state_history`, which are loaded only beside such a file.
test('automation/automation.ttrm declares `model automation`, and nothing but parameters and roles is defined there', () => {
  const files = own(project).filter(([, ast]) => ast.modelDirective?.modelCode === 'automation');
  assert.deepEqual(files.map(([uri]) => path.relative(hartlandRoot, uri.replace('file://', ''))), ['automation/automation.ttrm']);
  assert.deepEqual([...new Set(files.flatMap(([, ast]) => ast.definitions.map((d) => d.kind)))].sort(), ['parameter', 'role']);
});

// The veles view. veles and the lexicon build read `model/` alone; the lexicon build refuses a model that does not
// load, and veles would carry every unresolved automation reference as a load error. So nothing under `model/` may
// name an automation object: the world and the package live in `automation/`, and `model/` only gains `states:`.
test('`model/` alone (what veles and the lexicon build read) holds no automation file and validates clean', () => {
  const stray = own(modelOnly).filter(([, ast]) => ['automation', 'world'].includes(ast.modelDirective?.modelCode)).map(([uri]) => uri);
  assert.deepEqual(stray, []);
  const diags = validateAutomationProject(docsOf(modelOnly), { stdlib });
  assert.deepEqual(diags.map((d) => `${d.code}: ${d.message}`), []);
});

// ── the package ─────────────────────────────────────────────────────────────────────────────────────────────────
// parameter → [type, value]: the four the conceptual phases read (model/cn/tests/cn.test.mjs, C7).
const PARAMETERS = {
  tolerance: ['decimal', '0.01'],
  return_window: ['days', '30'],
  abuse_share: ['decimal', '0.40'],
  small_value: ['decimal', '15'],
};

test('the parameters, their types and values', () => {
  const got = Object.fromEntries([...ofKind('parameter')].map(([n, p]) => [n, [p.type?.name, render(entry(p, 'value'))]]));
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

// The writer's targets are a contract.
test('`writable:` on erp_db and automation_db is exactly this list', () => {
  const writable = Object.fromEntries(worlds[0].w.storages.filter((s) => s.manifest?.writable).map((s) => [s.name, render(s.manifest.writable)]));
  assert.deepEqual(writable, {
    erp_db: '[order.state, order.held_for, return_request_line.state, return_request_line.way, reorder_proposal, winback_mail]',
    automation_db: '[obligation, state_history, *_verdict, *_verdict_detail, *_verdict_current, approvals]',
  });
});

test('the four identities; the three executors, the engine with its egress', () => {
  const { w } = worlds[0];
  assert.deepEqual(w.identities.map((i) => [i.name, render(entry(i, 'principal')), render(entry(i, 'credential'))]), [
    ['automation_decider', 'svc-hartland-automation', 'TTR_CONN_AUTOMATION_DECIDER'],
    ['process_engine', 'process-engine', 'TTR_CONN_PROCESS_ENGINE'],
    ['maya', 'persona-maya', 'TTR_CONN_PERSONA_MAYA'],
    ['marketa', 'persona-marketa', 'TTR_CONN_PERSONA_MARKETA'],
  ]);
  assert.deepEqual(Object.fromEntries(w.executors.map((e) => [e.name, e.extends])), { engine: 'process_engine', n8n: 'n8n_l1', py: 'python_client' });
  assert.equal(render(w.executors.find((e) => e.name === 'n8n').manifest.connection), 'n8n_hartland');
  const engine = w.executors.find((e) => e.name === 'engine').manifest;
  assert.deepEqual(['url', 'egress_url', 'connection'].map((k) => render(engine[k])), [
    'http://process-engine.process-engine.svc/engine-rest', 'http://process-engine-egress.process-engine.svc/automation', 'engine_bp_dsk',
  ]);
});

test('the world defines no grant, deployment or process', () => {
  const { w } = worlds[0];
  for (const k of ['grants', 'deployments', 'processes']) assert.deepEqual(w[k] ?? [], [], k);
});

// ── the lifecycles on the attributes ──────────────────────────────────────────────────────────────────────
// entity.attribute → [states, transitions (absent ⇒ any)]
const LIFECYCLES = {
  'order.state': [['placed', 'held', 'released', 'cancelled'], { placed: ['held', 'released', 'cancelled'], held: ['released', 'cancelled'] }],
  'invoice.status': [['open', 'paid'], undefined],
  'return_request_line.state': [['received', 'rejected', 'settling', 'awaiting_goods', 'goods_received', 'not_returned', 'closed'],
    { received: ['rejected', 'settling', 'awaiting_goods'], awaiting_goods: ['goods_received', 'not_returned'], settling: ['closed'], goods_received: ['closed'] }],
  'reorder_proposal.state': [['proposed', 'approved', 'rejected', 'started'], undefined],
};

test('`states:` / `transitions:` on the four lifecycle attributes', () => {
  const got = {};
  for (const e of defs.filter((d) => d.kind === 'entity')) {
    for (const a of e.attributes ?? []) {
      if (!a.states) continue;
      got[`${e.name}.${a.name}`] = [a.states, a.transitions ? Object.fromEntries(a.transitions.map((t) => [t.from, t.to])) : undefined];
    }
  }
  assert.deepEqual(got, LIFECYCLES);
});

test('every value a lifecycle declares has a value label, and every value label is a declared state', () => {
  for (const [ref, [states]] of Object.entries(LIFECYCLES)) {
    const [entity, attribute] = ref.split('.');
    const a = defs.find((d) => d.kind === 'entity' && d.name === entity).attributes.find((x) => x.name === attribute);
    const labelled = (a.valueLabels?.entries ?? []).map((e) => e.key).sort();
    assert.deepEqual(labelled, [...states].sort(), ref);
  }
});
