import assert from 'node:assert/strict';
import { test } from 'node:test';
import { modelFiles } from '../../scripts/cn-model-snapshot.mjs';

// NH-D218 inventory at 399a73a9, after the nine exclusions and with the return_request view.
const roster = `
ap_invoice area area_okres asset_register assignment brand business
calendar campaign campaign_cost carrier chain channel_listing channel_price
channel_price_list competitor competitor_product competitor_sighting complaint cost_centre customer
customer_condition dc_invoice delivery_event delivery_point discount_budget dispatch_case document
document_golden dunning employee gl_account gl_journal goods_receipt goods_receipt_line
inbound_transport invoice invoice_line kraj legal_entity lifecycle_phase lifecycle_rule
menu_item okres org_unit payment payment_allocation pos_asset pos_handout
pos_loan pos_material price_agreement product product_line promotion promotion_eligibility
promotion_exclusion promotion_result prompt_rule purchase_order purchase_order_line region rep_prompt
return return_request return_request_line route route_stop sales_order sales_order_line
sales_order_line_discount sales_plan seasonal_exclusion shipment shop_receipt shop_receipt_line site
sku standard_price standard_price_list stock_day stock_movement stock_policy stockout
store supplier supplier_terms supply_plan tourplan vehicle visit
visit_observation visit_plan weather_daily
`.trim().split(/\s+/);
const sourceOnly = new Set(`
area_okres asset_register campaign_cost channel_price document_golden goods_receipt_line invoice_line
payment_allocation pos_handout purchase_order_line return_request_line sales_order_line sales_order_line_discount seasonal_exclusion
shop_receipt_line standard_price stock_movement
`.trim().split(/\s+/));

test('M1.1 preserves the approved direct ER roster, binding coverage and label split', () => {
  const sources = modelFiles();
  const binding = sources.get('binding/er2db.ttrm').toString('utf8');
  const owners = [...binding.matchAll(/^def er2db_entity \w+ \{ entity: er\.entity\.(\w+), target: \{ (table|view): db\.hartland\.(\w+) \} \}$/gm)];
  assert.deepEqual(owners.map(([, entity]) => entity).sort(), roster);
  for (const [, entity, kind, target] of owners) {
    assert.equal(target, entity);
    assert.equal(kind, entity === 'return_request' ? 'view' : 'table');
  }

  const names = new Set(roster);
  const entities = [...sources].filter(([path]) => path.startsWith('er/')).flatMap(([, bytes]) =>
    [...bytes.toString('utf8').matchAll(/^def entity (\w+) \{([\s\S]*?)^\}/gm)].filter(([, name]) => names.has(name)));
  assert.deepEqual(entities.map(([, name]) => name).sort(), roster);
  const attributes = entities.flatMap(([, name, body]) =>
    [...body.matchAll(/def attribute (\w+)/g)].map(([, attr]) => name + '.' + attr));
  const mapped = [...binding.matchAll(/^def er2db_attribute \w+ \{ attribute: er\.entity\.(\w+\.\w+), target: \{ column: db\.hartland\.(\w+)\.\w+ \} \}$/gm)];
  assert.equal(attributes.length, 739);
  assert.deepEqual(mapped.map(([, attribute]) => attribute).sort(), attributes.sort());
  for (const [, attribute, target] of mapped) assert.equal(target, attribute.split('.')[0]);

  assert.equal(entities.filter(([, name]) => sourceOnly.has(name)).length, 17);
  for (const [, name, body] of entities) {
    assert.match(body, /^    description: "[^"\n]*[áčďéěíňóřšťúůýž]/im, name);
    if (sourceOnly.has(name)) assert.doesNotMatch(body, /^    (displayLabel|labelPlural|label):/m, name);
    else assert.match(body, /^    displayLabel: \{ cs: "[^"\n]+" \}/m, name);
  }
});
