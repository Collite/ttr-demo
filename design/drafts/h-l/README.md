# Otázky H–L · neaktivní český návrh

Tento adresář obsahuje 12 původních otázek, tři návrhy případů rozsahu přístupu a šest návrhů dotazů na detektory. Každý soubor `*.case.yaml.wip` je samostatný návrh, nikoli vstup existujícího runneru. Neobsahuje skutečné identity, očekávané řádky, přiřazení práv ani tvrzení o trase FAST. Případy rozsahu vyjadřují otázku k budoucímu ověření, nikoli již platnou politiku. Chybějící nebo neověřený rozsah nesmí rozšířit přístup.

Původní otázky a detektory se vztahují k historickému zadání; časové údaje jako „dnes“ a „letos“ vyžadují rozhodné datum. Ukázky v `run-set/hartland/` používají oddělený syntetický pilot 2024–2025. Podobná otázka nebo stejný název S1–S6 nepřenáší hodnoty, výsledky, detekční práh ani platnost mezi světy. Zejména pilotní zápůjčky S5 nejsou měřením kvality rozhodování a pilotní promoční cíl S6 není původní nákladově podmíněný detektor.

Před případným zařazením do spustitelného korpusu je nutné samostatně rozhodnout o schématu případů, definicích měr a období, vstupních zdrojích, referenčních SQL a očekávaných řádcích, identitách a vynucení rozsahu, srovnání obou světů a ověření agenta. Pouhé odstranění přípony `.wip` není schválením ani ověřením.

Původní české znění a první omezení jsou zachována také v `agents/golem/shems/golem-hartland/questions-hl.cs.md.wip`; oddělené pilotní příklady jsou v `agents/golem/shems/golem-hartland/questions.cs.yaml.wip`.

## Co chybí k očekávaným řádkům

Každý historický případ potřebuje vlastní referenční SQL, přesný výstup a identifikaci shodného datového světa. Tabulka uvádí první vstup nebo rozhodnutí, bez něhož je nelze doložit.

| Případ | První chybějící podklad |
|---|---|
| `hl-01` | Rozhodné datum, vazba čistých tržeb na produktovou řadu Gold a Jihomoravský kraj a úplný předchozí měsíc. |
| `hl-02` | Historické promoce 2025 s úplnými obdobími, nenulovým základem a schválenou definicí nesplněného cíle. |
| `hl-03` | Schválený podklad marže a slevy pro Q3 2026 a časově platné přiřazení obchodních zástupců. Nákladová část zůstává pozastavena podle D89. |
| `hl-04` | Certifikovaný výsledek výběru stojanů podle předpovědi před rozhodnutím v letech 2024–2025 a jeho vazba na region. |
| `hl-05` | Vymezení kampaně Gold, skupin okresů a srovnávacího období s doloženým výsledkem. |
| `hl-06` | Definice prodeje, týdenní období a spolehlivá vazba teploty a prodeje na Moravskoslezský kraj. |
| `hl-07` | Historie přechodů z VIP, rozhodné datum a potvrzený rozsah zákazníků. |
| `hl-08` | Dnešní jednoznačný snímek Gold 200 g v Jirnech s platným minimem a předpovědí. |
| `hl-09` | Konkrétní dopravce, datum pondělí a pravidlo, podle něhož se trasa počítá jako zpožděná. |
| `hl-10` | Datum řezu, otevřené zůstatky po splatnosti, vazba na kanál a pravidlo viditelnosti. |
| `hl-11` | Definice obratu a dvě srovnatelná období se stejnou vazbou na kanál a značku. |
| `hl-12` | Definice získání zákazníka, rozhodné datum a časově a místně správné přiřazení pro Prahu. |

Případy `rozsah-01` až `rozsah-03` potřebují schválenou a prokazatelně vynucovanou politiku, autorizované testovací identity a vlastní očekávané výsledky. U `rozsah-02` musí být rozhodnuto mezi odmítnutím a povoleným omezeným pohledem. Detektory `s1`, `s2` a `s4` mají stejnojmenné dotazy, ale chybějí historické referenční výsledky a prahy. Přesné `story_s3`, `story_s5` a `story_s6` nejsou připravené. Podobné dotazy na získávání zákazníků, zápůjčky a promoční cíle mají jiný rozsah.

[Testovací případy syntetického pilotu](../../../scripts/fixtures/hartland-pilot-cases.cs.json) pokrývají dvanáct samostatných pilotních otázek nad devíti zmrazenými SQL scénami. Jsou pouze vstupem lokálních testů. Přijetí H–L dále vyžaduje schválené schéma případů a agenta, načítanou oblast a práva z politik, shodné výstupy modelu a slovníku na připnuté verzi, ověření runneru nad zaznamenanou odpovědí Iris a samostatné uvolnění S5.2 pro ověření FAST, detektorů a čtyřcestné shody na `bp-dsk`.
