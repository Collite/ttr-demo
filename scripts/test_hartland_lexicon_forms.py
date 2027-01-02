"""Check literal forms in active Czech sources. Resolver and fuzzy ranking have separate gates."""

from collections import defaultdict
import json
from pathlib import Path
import re
import unittest
from unicodedata import normalize


CS = Path(__file__).resolve().parents[1] / 'model' / 'lexicon' / 'cs'
TERM = re.compile(r'^\s*def term (\w+)\s*\{(.*?)\}', re.MULTILINE | re.DOTALL)
TARGET = re.compile(r'\bfor:\s*([\w.]+)')
FORMS = re.compile(r'\bforms:\s*(\[(?:[^\]"\\]|"(?:\\.|[^"\\])*")*\])')


def key(form):
    return normalize('NFC', form.casefold())


class HartlandLexiconForms(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.entries = defaultdict(set)
        cls.declared_targets = set()
        for path in CS.rglob('*.ttrm'):
            for name, body in TERM.findall(path.read_text(encoding='utf-8')):
                target = TARGET.search(body).group(1)
                cls.declared_targets.add(target)
                forms = FORMS.search(body)
                if forms:
                    for form in json.loads(forms.group(1)):
                        cls.entries[key(form)].add((name, target))

    def targets(self, form):
        return {target for _, target in self.entries[key(form)]}

    def test_visit_plan_cycle_and_linked_order_are_distinct(self):
        cases = {
            'plány návštěv': 'er.entity.visit_plan',
            'cyklus návštěv prodejny': 'er.entity.tourplan',
            'návštěvy': 'er.entity.visit',
            'uskutečněné návštěvy prodejen': 'er.entity.visit',
            'obchodní návštěvy s příznakem objednávky': 'er.entity.visit_order_observation',
            'obchodních návštěv s příznakem objednávky': 'er.entity.visit_order_observation',
            'příznak objednávky navázané na návštěvu': 'er.entity.visit_order_observation.has_linked_order',
            'návštěvy s výsledkem objednávka': 'md.measure.visitsWithRecordedOrder',
        }
        for form, target in cases.items():
            with self.subTest(form=form):
                self.assertEqual(self.targets(form), {target})

    def test_qualified_modrice_keeps_dc_and_town_separate(self):
        site, town = 'db.hartland.site.name', 'er.entity.store.town'
        self.assertEqual(self.targets('Modřice'), {site, town})
        self.assertEqual(self.entries[key('distribučního centra Modřice')], {('site_dc_modrice_cs', site)})
        self.assertEqual(self.targets('městě Modřicích'), {town})
        self.assertEqual(self.entries[key('distribučním centru v Modřicích')], {('pilot_dc_modrice_qualified_cs', site)})
        self.assertEqual(self.entries[key('obci Modřicích')], {('pilot_town_modrice_qualified_cs', town)})
        self.assertEqual(self.entries[key('distribučním centru v Jirnech')], {('pilot_dc_jirny_qualified_cs', site)})

    def test_sku_anchors_preserve_product_and_pack_distinction(self):
        product = 'db.hartland.product.name'
        for form, term in {
            'klasik': 'product_classic_cs',
            'zlatý kafe': 'product_gold_cs',
            'trojka': 'product_3v1_cs',
        }.items():
            with self.subTest(form=form):
                self.assertEqual(self.entries[key(form)], {(term, product)})
        self.assertEqual(self.targets('velká sklenice'), {'db.hartland.sku.pack_format'})
        self.assertEqual(self.targets('2931000000180'), {'er.entity.sku.code'})
        self.assertEqual(self.entries[key('Harcafé Gold ve sklenici 200 g')], {
            ('pilot_sku_gold_200g_qualified_cs', 'er.entity.sku.name'),
        })
        sku_targets = self.targets('Harcafé Gold, sklenice 200 g')
        self.assertIn('er.entity.sku.name', sku_targets)
        self.assertLessEqual(sku_targets, {'er.entity.sku.name', 'db.hartland.sku.name'})

    def test_source_only_entities_have_no_direct_terms(self):
        source_only = (
            'area_okres', 'asset_register', 'campaign_cost', 'channel_price',
            'document_golden', 'goods_receipt_line', 'invoice_line',
            'payment_allocation', 'pos_handout', 'purchase_order_line',
            'return_request_line', 'sales_order_line', 'sales_order_line_discount',
            'seasonal_exclusion', 'shop_receipt_line', 'standard_price', 'stock_movement',
        )
        for entity in source_only:
            with self.subTest(entity=entity):
                self.assertNotIn(f'er.entity.{entity}', self.declared_targets)
        self.assertIn('er.entity.d214_returns.request_line_id', self.declared_targets)
        self.assertIn('md.measure.returnKnownRequestLines', self.declared_targets)

    def test_qualified_d214_measure_forms(self):
        cases = {
            'hrubá částka dobropisu v pozorování vratek': 'returnSignedGross',
            'částka vrácené platby v pozorování vratek': 'returnSignedRefund',
            'množství v pozorování nákupu médií': 'mediaQuantity',
            'jednotková sazba v pozorování nákupu médií': 'mediaUnitRate',
            'částka v pozorování nákupu médií': 'mediaAmount',
        }
        for form, measure in cases.items():
            with self.subTest(form=form):
                self.assertEqual(self.targets(form), {f'md.measure.{measure}'})
