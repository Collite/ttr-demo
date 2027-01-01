import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { test } from 'node:test';

const root = new URL('../../', import.meta.url);

function model(path) {
  return readFileSync(new URL(path, root), 'utf8').replace(/^\s*\/\/[^\n]*$/gm, '');
}

function declaration(source, type, name) {
  const block = source.split(/(?=^def )/m).find(text => text.startsWith(`def ${type} ${name} {`));
  assert.ok(block, `${type} ${name}`);
  return block;
}

test('document variants partition one grounded registry family', () => {
  const kinds = model('cn/kinds.ttrm');
  const quality = declaration(model('cn/qualities.ttrm'), 'quality', 'document_family');
  assert.match(quality, /of:\s*Document\b/);
  assert.match(quality, /grounds:\s*er\.entity\.document\.family\b/);

  const document = declaration(model('er/documents.ttrm'), 'entity', 'document');
  const family = document.split('def attribute family {')[1].split('def attribute received_at')[0];
  const storedFamilies = [...family.matchAll(/"([a-z_]+)"\s*:\s*\{/g)].map(match => match[1]).sort();
  const variants = kinds.split(/(?=^def )/m).filter(block => /^def variant \w+\s*\{\s*of:\s*Document\b/.test(block));
  const filteredFamilies = variants.map(block => {
    const filter = block.match(/definition:\s*"""document_family\s*=\s*'([a-z_]+)'"""/);
    assert.ok(filter, block.trim());
    return filter[1];
  }).sort();
  assert.equal(variants.length, 8);
  assert.deepEqual(filteredFamilies, storedFamilies);
});

test('partner and rule variants use their recorded identity and rule validity', () => {
  const bindings = model('binding/cn.ttrm');
  for (const [concept, binding, entity] of [
    ['Chain', 'chain_cn', 'chain'],
    ['Carrier', 'carrier_cn', 'carrier'],
    ['PromptRule', 'prompt_rule_cn', 'prompt_rule'],
    ['LifecycleRule', 'lifecycle_rule_cn', 'lifecycle_rule'],
    ['StockPolicy', 'stock_policy_cn', 'stock_policy'],
  ]) {
    const block = declaration(bindings, 'cn2er_kind', binding);
    assert.ok(block.includes(`kind: cn.${concept}, target: er.entity.${entity}`), concept);
    if (concept !== 'Chain' && concept !== 'Carrier') {
      assert.ok(block.includes(`start: er.entity.${entity}.valid_from`), concept);
      assert.ok(block.includes(`end: er.entity.${entity}.valid_to`), concept);
    }
  }
});

test('dispatch transitions share the case row and missing closure stays unknown', () => {
  const bindings = model('binding/cn.ttrm');
  const dispatch = declaration(bindings, 'cn2er_kind', 'dispatch_case_cn');
  assert.match(dispatch, /end:\s*er\.entity\.dispatch_case\.closed_at,\s*end_open:\s*unknown\b/);
  assert.match(dispatch, /deliveryevent:\s*\[er\.relation\.rel_dispatch_case_delivery_event\]/);
  for (const [name, instant] of [['dispatch_opened_cn', 'opened_at'], ['dispatch_closed_cn', 'closed_at']]) {
    const event = declaration(bindings, 'cn2er_event', name);
    assert.ok(event.includes(`at: er.entity.dispatch_case.${instant}`), name);
    assert.match(event, /dispatchcase:\s*\[\]/);
  }
  assert.match(declaration(model('cn/events.ttrm'), 'event', 'DispatchCaseOpened'), /Employee as dispatcher\b/);
});

test('unreported visit uses the explicit false flag with no inferred arrival', () => {
  const phase = declaration(model('cn/recipes.ttrm'), 'phase', 'UnreportedVisit');
  assert.match(phase, /of:\s*Visit\b/);
  assert.match(phase, /definition:\s*"""visit_recorded\s*=\s*false"""/);

  const qualities = model('cn/qualities.ttrm');
  const recorded = declaration(qualities, 'quality', 'visit_recorded');
  const arrival = declaration(qualities, 'quality', 'visit_arrived_at');
  assert.match(recorded, /grounds:\s*er\.entity\.visit\.recorded\b/);
  assert.match(arrival, /grounds:\s*er\.entity\.visit\.arrived_at\b/);
  assert.match(declaration(model('cn/events.ttrm'), 'event', 'Visit'), /period:\s*\{\s*at:\s*visit_arrived_at\b/);
  assert.match(declaration(model('binding/cn.ttrm'), 'cn2er_event', 'visit_cn'), /target:\s*er\.entity\.visit\b/);

  const bridge = model('binding/er2db.ttrm');
  assert.match(declaration(bridge, 'er2db_attribute', 'visit_recorded_map'), /column:\s*db\.hartland\.visit\.recorded\b/);
  assert.match(declaration(bridge, 'er2db_attribute', 'visit_arrived_at_map'), /column:\s*db\.hartland\.visit\.time_in\b/);
});

test('descriptive assignment phases do not activate employee roles or grouped stock', () => {
  const phases = model('cn/phases.ttrm');
  for (const [name, kind] of [
    ['RecordedRepAssignment', 'rep_area'],
    ['RecordedAreaManagerAssignment', 'area_manager_region'],
    ['RecordedKeyAccountAssignment', 'kam_customer'],
    ['RecordedProductManagerAssignment', 'pm_line'],
    ['RecordedDispatcherAssignment', 'dispatcher_dc'],
  ]) {
    const phase = declaration(phases, 'phase', name);
    assert.match(phase, /a\.period contains :as_of/);
    assert.ok(phase.includes(`assignment_type = '${kind}'`), name);
  }

  const roles = model('cn/roles.ttrm');
  const bindings = model('binding/cn.ttrm');
  for (const role of ['Rep', 'AreaManager', 'KeyAccountManager', 'ProductManager', 'Dispatcher']) {
    assert.doesNotMatch(declaration(roles, 'role', role), /\bgrounds:/);
    assert.doesNotMatch(bindings, new RegExp(`\\brole:\\s*cn\\.${role}\\b`));
  }

  for (const layer of ['cn', 'binding']) {
    for (const path of readdirSync(new URL(`${layer}/`, root))) {
      if (path.endsWith('.ttrm')) {
        assert.doesNotMatch(model(`${layer}/${path}`), /\b(?:StockCoverAggregateObservation|stock_cover_observation)\b/);
      }
    }
  }
});
