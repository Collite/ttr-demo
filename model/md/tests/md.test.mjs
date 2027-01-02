import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { test } from 'node:test';

const root = new URL('../../../', import.meta.url);
const read = path => readFileSync(new URL(path, root), 'utf8');

function definition(source, kind, name) {
  const start = new RegExp('^def ' + kind + ' ' + name + ' \\{', 'm').exec(source);
  assert.ok(start, kind + ' ' + name);
  return source.slice(start.index).split(/\r?\n(?=def )/, 1)[0];
}

function assertGrain(cubelet, expected) {
  const grain = /grain:\s*\[([^\]]+)\]/.exec(cubelet);
  assert.ok(grain, 'cubelet grain');
  const attributes = grain[1].split(',').map(attribute => attribute.trim());
  const dimensions = attributes.map(attribute => attribute.split('.')[0]);
  assert.equal(new Set(dimensions).size, dimensions.length, 'one grain attribute per dimension');
  assert.deepEqual(attributes, expected);
}

function pilotTable(name) {
  const table = new RegExp('^CREATE TABLE hartland\\."' + name + '" \\([\\s\\S]*?^\\);', 'm');
  const ddl = table.exec(read('pilot/base.sql'));
  assert.ok(ddl, name);
  assert.ok(read('pilot/grants.sql').includes('GRANT SELECT ON hartland."' + name + '" TO nh_reader;'), name);
  return ddl[0];
}

test('ordered sales bindings preserve header and line grain and the direct SKU SUM contract', () => {
  const md = read('model/md/ordered-sales.ttrm');
  const db = read('model/binding/md2db-ordered-sales.ttrm');
  const line = definition(md, 'cubelet', 'salesOrderLines');
  const header = definition(md, 'cubelet', 'salesOrders');
  const lineBinding = definition(db, 'md2db_cubelet', 'sales_order_lines_fact');
  const headerBinding = definition(db, 'md2db_cubelet', 'sales_orders_fact');
  const lineTable = pilotTable('sales_order_line');
  const headerTable = pilotTable('sales_order');

  assertGrain(line, ['SalesOrderLine.lineId', 'SalesOrder.orderId', 'Product.skuId']);
  assert.match(line, /measures: \[orderedCases, orderedPieces, salesOrderLineCount\]/);
  assertGrain(header, [
    'SalesOrder.orderId', 'Customer.customerId', 'Calendar.day', 'Channel.channel',
    'Salesforce.employeeId', 'DistributionCentre.siteId',
  ]);
  assert.match(header, /measures: \[salesOrderCount\]/);
  assert.match(definition(md, 'measure', 'orderedCases'), /aggregation: sum/);
  assert.match(definition(md, 'measure', 'salesOrderCount'), /aggregation: count\s*\}/);
  assert.match(definition(md, 'measure', 'salesOrderLineCount'), /aggregation: count\s*\}/);
  assert.match(lineBinding, /cubelet: md\.salesOrderLines, target: db\.hartland\.sales_order_line, shape: wide/);
  assert.match(lineBinding, /SalesOrderLine\.lineId: sales_order_line_id, SalesOrder\.orderId: sales_order_id, Product\.skuId: sku_id/);
  assert.match(lineBinding, /measures: \{ orderedCases: qty_cases, orderedPieces: qty_pieces, salesOrderLineCount: sales_order_line_id \}/);
  assert.doesNotMatch(lineBinding, /SalesOrder\.status|SalesOrderLine\.isFreeGoods|Customer\.|Calendar\.|Salesforce\./);
  assert.match(headerBinding, /cubelet: md\.salesOrders, target: db\.hartland\.sales_order, shape: wide/);
  assert.match(headerBinding, /SalesOrder\.orderId: sales_order_id/);
  assert.match(headerBinding, /Salesforce\.employeeId: taken_by_employee_id/);
  assert.match(headerBinding, /measures: \{ salesOrderCount: sales_order_id \}/);
  assert.doesNotMatch(headerBinding, /SalesOrder\.status|SalesOrderLine\.|Product\.skuId|orderedCases/);
  assert.match(lineTable, /PRIMARY KEY \(sales_order_line_id\)/);
  assert.match(lineTable, /sku_id bigint NOT NULL/);
  assert.match(lineTable, /qty_cases numeric\(12,3\) NOT NULL/);
  assert.match(lineTable, /is_free_goods boolean NOT NULL/);
  assert.match(headerTable, /PRIMARY KEY \(sales_order_id\)/);
  assert.match(headerTable, /status text NOT NULL/);
  assert.match(headerTable, /^\s+taken_by_employee_id bigint,$/m);
});

test('purchase order line quantities have a direct purchase-only binding', () => {
  const cubelet = definition(read('model/md/cubelets.ttrm'), 'cubelet', 'purchaseOrderLines');
  const measure = definition(read('model/md/measures.ttrm'), 'measure', 'purchaseOrderedCases');
  const bindings = read('model/binding/md2db.ttrm');
  const binding = definition(bindings, 'md2db_cubelet', 'purchase_order_lines_fact');
  const table = pilotTable('purchase_order_line');

  assertGrain(cubelet, ['PurchaseOrderLine.lineId', 'PurchaseOrder.orderId', 'Product.skuId']);
  assert.match(cubelet, /measures: \[purchaseOrderedCases\]/);
  assert.match(measure, /aggregation: sum/);
  assert.match(binding, /cubelet: md\.purchaseOrderLines, target: db\.hartland\.purchase_order_line, shape: wide/);
  assert.match(binding, /attributes: \{ PurchaseOrderLine\.lineId: purchase_order_line_id, PurchaseOrder\.orderId: purchase_order_id, Product\.skuId: sku_id \}/);
  assert.match(binding, /measures: \{ purchaseOrderedCases: qty_cases \}/);
  assert.match(definition(bindings, 'md2db_cubelet', 'purchases_fact'), /target: db\.hartland\.purchases,/);
  assert.match(table, /PRIMARY KEY \(purchase_order_line_id\)/);
  assert.match(table, /purchase_order_id bigint NOT NULL/);
  assert.match(table, /sku_id bigint NOT NULL/);
  assert.match(table, /qty_cases numeric\(12,3\) NOT NULL/);
});

test('ISO year and geography map drafts document reference columns without active rollup bindings', () => {
  const md = read('model/md/dimensions.ttrm');
  const maps = read('model/md/candidate-rollup-maps.ttrm.wip');
  const bindings = read('model/binding/md2db-candidate-rollup-maps.ttrm.wip');
  const calendar = definition(md, 'dimension', 'Calendar');
  const store = definition(md, 'dimension', 'Store');
  const geography = definition(md, 'dimension', 'Geography');
  const calendarTable = pilotTable('calendar');
  const storeTable = pilotTable('store');
  const okresTable = pilotTable('okres');

  const mapNames = /^(?:def map|def md2db_map)\s+(?:calendar_day_to_iso_year|store_to_okres|okres_id_to_kraj)(?:_map)?\b/m;
  const coordinateBindings = /\b(?:Calendar\.isoYear|Store\.okresId|Geography\.okresId)\s*:/;
  for (const dir of ['model/md/', 'model/binding/']) {
    for (const file of readdirSync(new URL(dir, root)).filter(name => /\.ttrm?$/.test(name))) {
      const source = read(dir + file);
      assert.doesNotMatch(source, mapNames, file);
      assert.doesNotMatch(source, coordinateBindings, file);
    }
  }

  assert.match(calendar, /def attribute year \{ domain: md\.Year,/);
  assert.match(calendar, /def attribute isoYear \{ domain: md\.IsoYear,/);
  assert.match(definition(maps, 'map', 'calendar_day_to_iso_year'), /from: md\.Day, to: md\.IsoYear/);
  assert.match(definition(bindings, 'md2db_map', 'calendar_day_to_iso_year_map'), /map: md\.calendar_day_to_iso_year, target: db\.hartland\.calendar, columns: \{ Day: day, IsoYear: iso_year \}/);
  assert.match(calendarTable, /PRIMARY KEY \(day\)/);
  assert.match(calendarTable, /iso_year integer NOT NULL/);

  assert.match(store, /def attribute okresId \{ domain: md\.OkresId,/);
  assert.match(geography, /key: okresCode/);
  assert.match(geography, /def attribute okresId \{ domain: md\.OkresId,/);
  assert.match(definition(maps, 'map', 'store_to_okres'), /from: md\.StoreId, to: md\.OkresId/);
  assert.match(definition(maps, 'map', 'okres_id_to_kraj'), /from: md\.OkresId, to: md\.KrajId/);
  assert.match(definition(bindings, 'md2db_map', 'store_to_okres_map'), /map: md\.store_to_okres, target: db\.hartland\.store,\s+columns: \{ StoreId: store_id, OkresId: okres_id \}/);
  assert.match(definition(bindings, 'md2db_map', 'okres_id_to_kraj_map'), /map: md\.okres_id_to_kraj, target: db\.hartland\.okres,\s+columns: \{ OkresId: okres_id, KrajId: kraj_id \}/);
  assert.match(storeTable, /PRIMARY KEY \(store_id\)/);
  assert.match(storeTable, /okres_id bigint NOT NULL/);
  assert.match(okresTable, /PRIMARY KEY \(okres_id\)/);
  assert.match(okresTable, /kraj_id bigint NOT NULL/);
});

test('recorded loans count source rows and preserve optional return and store data', () => {
  const cubelet = definition(read('model/md/cubelets.ttrm'), 'cubelet', 'posLoans');
  const measures = read('model/md/measures.ttrm');
  const binding = definition(read('model/binding/md2db.ttrm'), 'md2db_cubelet', 'pos_loans_fact');
  const table = pilotTable('pos_loan');

  assertGrain(cubelet, ['PosLoan.loanId', 'Store.storeId', 'Customer.customerId', 'PosAsset.assetId', 'Calendar.day']);
  assert.match(cubelet, /measures: \[recordedPosLoanRows\]/);
  assert.match(definition(measures, 'measure', 'assets'), /aggregation: countDistinct/);
  assert.match(definition(measures, 'measure', 'recordedPosLoanRows'), /aggregation: count\s*\}/);
  assert.match(binding, /target: db\.hartland\.pos_loan, shape: wide/);
  assert.match(binding, /PosLoan\.loanId: pos_loan_id, Store\.storeId: store_id/);
  assert.match(binding, /Calendar\.day: lent_on/);
  assert.doesNotMatch(binding, /PosLoan\.returnedOn/);
  assert.match(binding, /measures: \{ recordedPosLoanRows: pos_loan_id \}/);
  assert.match(table, /PRIMARY KEY \(pos_loan_id\)/);
  assert.match(table, /^\s+store_id bigint,$/m);
  assert.match(table, /^\s+returned_on date,$/m);
});

test('return observation rows count the pilot snapshot key; distinct link counts stay unbound', () => {
  const md = read('model/md/d214-observations.ttrm');
  const cubelet = definition(md, 'cubelet', 'returnCreditObservation');
  const status = definition(md, 'dimension', 'returnObservationStatus');
  const binding = definition(read('model/binding/d214-observations.ttrm'), 'md2db_cubelet', 'returnCreditObservationFact');
  const feeds = read('pilot/feeds.sql');
  const distinctCounts = [
    'returnKnownRequestLines', 'returnKnownCreditInvoices',
    'returnKnownCreditNotes', 'returnKnownRefundPayments', 'returnKnownSourcePayments',
  ];

  assert.match(feeds, /ALTER TABLE nh_input\.d214_returns ADD PRIMARY KEY\(snapshot_row_id\);/);
  assert.match(feeds, /^CREATE VIEW hartland\.d214_returns AS SELECT snapshot_row_id, [\w, ]+ FROM nh_input\.d214_returns;$/m);
  assert.match(feeds, /GRANT SELECT ON hartland\.d214_returns TO nh_reader;/);
  assertGrain(cubelet, ['returnObservation.rowId', 'returnObservationStatus.status']);
  assert.match(definition(md, 'dimension', 'returnObservation'), /def attribute status \{ domain: md\.Text,/);
  assert.match(status, /key: status/);
  assert.match(status, /def attribute status \{ domain: md\.Text, isKey: true,/);
  assert.match(definition(md, 'measure', 'returnObservationRows'), /aggregation: count\s*\}/);
  assert.match(cubelet, /measures: \[returnSignedGross, returnSignedRefund, returnObservationRows\]/);
  assert.match(binding, /cubelet: md\.returnCreditObservation, target: db\.hartland\.d214_returns, shape: wide/);
  assert.match(binding, /attributes: \{ returnObservation\.rowId: snapshot_row_id, returnObservationStatus\.status: status \}/);
  assert.match(binding, /measures: \{ returnSignedGross: signed_gross, returnSignedRefund: signed_refund, returnObservationRows: snapshot_row_id \}/);
  for (const measure of distinctCounts) {
    assert.match(definition(md, 'measure', measure), /aggregation: countDistinct/);
  }
});

test('media purchase row identity and source are separate directly bound grain dimensions', () => {
  const md = read('model/md/d214-observations.ttrm');
  const cubelet = definition(md, 'cubelet', 'mediaPurchaseObservation');
  const source = definition(md, 'dimension', 'mediaObservationSource');
  const binding = definition(read('model/binding/d214-observations.ttrm'), 'md2db_cubelet', 'mediaPurchaseObservationFact');
  const feeds = read('pilot/feeds.sql');

  assert.match(feeds, /ALTER TABLE nh_input\.d214_media ADD PRIMARY KEY\(snapshot_row_id\);/);
  assert.match(feeds, /^CREATE VIEW hartland\.d214_media AS SELECT snapshot_row_id, [\w, ]+ FROM nh_input\.d214_media;$/m);
  assert.match(feeds, /GRANT SELECT ON hartland\.d214_media TO nh_reader;/);
  assertGrain(cubelet, ['mediaObservation.rowId', 'mediaObservationSource.source']);
  assert.match(definition(md, 'dimension', 'mediaObservation'), /def attribute source \{ domain: md\.Text,/);
  assert.match(source, /key: source/);
  assert.match(source, /def attribute source \{ domain: md\.Text, isKey: true,/);
  assert.match(binding, /cubelet: md\.mediaPurchaseObservation, target: db\.hartland\.d214_media, shape: wide/);
  assert.match(binding, /attributes: \{ mediaObservation\.rowId: snapshot_row_id, mediaObservationSource\.source: source \}/);
  assert.match(binding, /measures: \{ mediaQuantity: quantity, mediaUnitRate: unit_rate, mediaAmount: amount \}/);
});
