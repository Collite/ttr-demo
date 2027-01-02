# M2 — analytický model: stav integrace

Tento přírůstek je příprava migrace, nikoli formální schválení M2 ani certifikace čtečky. Pilot a historie používají shodné definice, ale jejich vstupy, snímky a lokální identifikátory řádků se nesmějí slučovat.

## Rozsah před doplněním 30. prosince

- Před doplněním objednávek a nových měr bylo v modelu 14 analytických souborů a deset souborů fyzických vazeb. Obsahovaly 36 cubeletů, 70 dimenzí, 104 měr, 18 domén, šest map a tři hierarchie; 34 vazeb cubelet–databáze a šest mapovacích vazeb. Tyto počty se týkají návrhu M2, nikoli samostatně funkčního modelu v tomto stromu: část databázových deklarací dodává společná integrace M1.
- Pět publikovaných pozorovacích pohledů má vlastní cubelet a vazbu: `d207_attainment`, `d207_fifo`, `d206_stock_cover`, `d214_returns` a `d214_media`. Poslední dva byly doplněny v M2. Dobropis, vrácená platba a datum jejich zápisu nejsou důkazem fyzického přijetí ani odeslání náhrady. Nákup médií je simulovaný vstup, ne tržba ani účinek kampaně.
- Původních 336 vlastností `label`, které připnutá gramatika nepřijímala, je převedeno na české lokalizované `description`. Popis sám nezaručuje stejný zobrazovaný název ani vyhledávací termín: prezentaci a návaznost na český lexikon je nutné ověřit s M3. Žádné popisky ani hodnoty se nepřekládají na anglické.

## D89 a nedokončené vazby

- Účetní cubelet `gl`, cubelet úplných výsledků promoce a jejich vazby zůstávají pouze v komentářích. Stejně jsou pozastaveny míry `promotionCost`, `incrementalCustomerMargin` a `incrementalNetRevenue`, protože jejich úplný zdroj není doložen. Neprovádí se rozvrh nákladů ani závislá uzávěrka. M3 ponechává tyto tři termíny v návrhu mimo aktivní slovník.
- Obecný `plan` zůstává bez vazby, aby se nesčítaly verze 0 a 3. Oddělené `planBudget` a `planForecast` mají vazby na příslušné filtrované pohledy; chybějící řádek není nula. Cubelet `sales` je zatím bez aktivní vazby: návrh `binding/md2db-sales.ttrm.wip` zůstává oddělený do ověření dostupnosti, oprávnění a závislostí materializovaného zdroje `sales_pl`, jehož úplná definice obsahuje nákladové položky. Aktivace neznamená souhlas s D89.
- Denní zásoba je stav, čtrnáctidenní výhledy se překrývají a procenta nejsou aditivní. `latestValid`, `max` a `nonAdditive` jsou modelové deklarace, nikoli prokázaná ochrana proti chybnému součtu. Vratky mohou opakovat tentýž dobropis či platbu na více řádcích; měny a jednotky nákupů médií se nesmějí míchat. Výpočty, nulovost a granularitu je třeba ověřit na příslušném poskytovateli a pomocí čtečky před vystavením.

## Statické ověření a otevřená integrace

- Ve společném sestavení M1–M5 existuje všech 14 databázových cílů, které v původním samostatném stromu M2 chyběly. Porovnání 34 aktivních vazeb a šesti map se společnými deklaracemi nenašlo chybějící cíl ani pojmenovaný sloupec. U cubeletů nebyl nalezen chybějící atribut zrna, nedefinovaná míra ani chybějící položka zrna nebo míry v aktivní vazbě. Nenavázány zůstávají `sales` a obecný `plan`.
- Striktní loader 0.21.1 načetl 139 zdrojů bez hlášených problémů. Resolver vytvořil index pro tři balíčky a 139 entit. Tyto kontroly nejsou důkazem dostupných fyzických tabulek, dat, oprávnění, správných součtů, úplného lexikonového pokrytí ani průchodu dotazu.
- Před vystavením je třeba ověřit zvolený pilotní či historický poskytovatel, skutečné pohledy a obnovu, sloupcová a řádková oprávnění, včetně nepřístupnosti D89 a scoreru, a soulad nulových hodnot. Výsledky nad oběma světy se nesmějí zaměnit. Míry, které vyžadují nedoložené vstupy nebo spojení, nesmějí být nahrazeny nulou ani odhadem.
- Index balíčků, snímek modelu a český slovník byly vytvořeny společně. Formální přijetí M2, porovnání jedné hodnoty napříč čtečkami, výkonové testy a živé ověření zůstávají otevřené.

## Devět ukázek — analytické vazby

- Pozorovací cubelety pro FIFO, denní krytí, plnění promoce, média a vratky zachovávají zrno jednotlivých snímků. Neprokazují samy výsledky scén `chrudim`, `stock`, `targets`, `tv` a `refunds`: zbývají příslušná spojení, filtry, podmíněné či rozlišené počty a ověření překladu i viditelnosti zdroje.
- `season` a `stores` používají objednané kartony z řádků objednávek; `visits` počítá návštěvy se skutečně navázanou objednávkou a `loans` jednotlivé zápůjčky a medián. Žádný z těchto výsledků nelze pokládat za ověřený jen z přítomnosti dimenzí nebo popisného ER dotazu. Obecné `sales` a `plan` zůstávají bez aktivní vazby; filtrované rozpočet a výhled mají oddělené vazby.
- První následné ověření po samostatném povolení je porovnání součtu objednaných kartonů podle SKU přes připnutou čtečku se stejnou projekcí SQL nad pilotem. Plný analytický souhrn ukázky `refunds` vyžaduje podporu rozlišených počtů i ověření zdroje, NULL a oprávnění. Připravené jsou samostatné ukázky pro pilot a historii. D89, nákladové a maržové míry vyžadují samostatné rozhodnutí.

## Objednávky — zdrojový přírůstek 30. prosince

- `salesOrderLines` váže řádek na SKU a identitu objednávky. Míry sčítají objednané kartony a kusy a počítají řádky podle primárního klíče. `salesOrders` váže samostatnou hlavičku na datum, zákazníka, kanál, volitelného pracovníka a distribuční centrum a počítá hlavičky podle primárního klíče. Rozlišený počet objednávek z množiny řádků čeká na podporu `countDistinct`.
- Zahrnuty jsou uložené stavy a řádky zboží zdarma. Objednaný objem není dodání ani zaúčtovaná tržba; ceny za jednotku a nákladové položky se nesčítají jako hodnoty řádků. Spojený pohled pro filtrování po datu či zákazníkovi zůstává konkrétním neaktivním návrhem `binding/md2db-ordered-sales-joined.ttrm.wip` do doložení poskytovatele a překladu. Chybějící pracovník zůstává NULL.
- Před vystavením zkontrolovat načtení, granularitu, podporu spojení, práva, stavy a počet rozlišených objednávek ve zvoleném pilotním či historickém zdroji. Tento zdrojový přírůstek nebyl testován ani ověřen a není přijetím M2. Původní `sales_pl`, D89, finance a obecný plán zůstávají pozastavené; filtrovaný rozpočet a výhled se nemění.

## Dimenze zákazníka, prodejny a kalendáře — 30. prosince

- Domény rozlišují fyzické klíče zákazníka, prodejny a řetězce. Přímé mapy používají `customer.chain_id`, `customer.store_id` a `store.chain_id`; všechny tři cíle jsou ve zdroji volitelné. Změna domén klíčů se týká všech existujících cubeletů sdílejících tyto dimenze a musí projít společným načtením i ověřením čtečky. NULL se nenahrazuje a bez ověření nelze tvrdit, že jej překladač uchová při spojení.
- Kalendář poskytuje samostatné mapy dne na uložený kalendářní rok, číslo měsíce, čtvrtletí a týdne. Čísla měsíců, čtvrtletí a týdnů se opakují mezi roky; týden může přesáhnout měsíc a ISO rok se může lišit od kalendářního. Proto zde nevzniká hierarchie týden → měsíc ani jednoznačný období klíč z čísla samotného. Souhrny období vyžadují odpovídající složený klíč a ověření.
- Mapy popisují zdrojové vztahy. Analytické čtení potřebuje pro každý použitý atribut konkrétní vazbu cubeletu, podporovaný překlad a ověřené zachování řádků. Návrhy map dne na ISO rok a prodejny přes okres do kraje jsou v souborech `md/candidate-rollup-maps.ttrm.wip` a `binding/md2db-candidate-rollup-maps.ttrm.wip`. Ověření časové platnosti členství v řetězci i zachování NULL při spojení zůstává otevřené.

- Stav objednávky, příznak zboží zdarma a datum vrácení zápůjčky jsou popisné atributy. Zrno v daných dimenzích určuje identifikátor zdrojového záznamu. `posLoans.recordedPosLoanRows` počítá unikátní klíče zápůjček v tabulce. Počet různých inventárních kusů a medián délky zápůjčky vyžadují samostatnou podporu překladu.

## Počty známých vazeb vratek — 30. prosince

- Míra `returnObservationRows` počítá řádky pilotního pohledu `hartland.d214_returns` podle `snapshot_row_id`. Pohled přímo promítá tabulku s primárním klíčem na tomto sloupci. Pět rozlišených měr žádostí, dokladů a plateb má sémantické deklarace a čeká na podporu `countDistinct` před připojením k analytické vazbě. Tyto míry mají započítat každý známý identifikátor jednou v rozsahu dotazu i při opakovaném výskytu ve snímku.
- Řádek žádosti, opravná faktura, dobropis, původní platba a vratná platba jsou různé množiny. Tyto počty nedokazují úplné vypořádání, příjem zboží ani odeslání náhrady; rozdělení podle stavu nebo řešení může tentýž doklad uvést ve více skupinách. Součty peněz ani párování plateb z toho neplynou. Stávající číselné hodnoty s `max` zůstávají pouze výběrem pozorované hodnoty na zrnu řádku, ne bezpečným celkovým součtem.
- Jde výhradně o zdrojové deklarace. Ověření překladu `countDistinct`, chování NULL, rozsahu rolí, duplicit, oprávnění a zvoleného poskytovatele zůstává otevřené; bez něj nelze počty vystavit jako ověřený výsledek ani přijmout M2.

## Jedna hodnota — neaktivní případ

- `design/drafts/one-number/net-revenue-2025.yaml.wip` zachycuje čtyři zamýšlená čtení a jejich společný rozsah, zrno a hranici odsouhlasení bez dotazů, výpočtu nebo očekávané hodnoty. Současná nefinanční entita `sales` čisté tržby nevystavuje, analytická vazba na `sales_pl` je neaktivní a účetní část vyžaduje nedoložené vstupy a samostatné uvolnění. Objednaný objem není náhradou za účetní tržby; D89 zůstává pozastaven.
- Případ není spustitelný kontrakt ani důkaz shody. Zdroj, oprávnění, měna, časové a účetní vymezení, NULL a přesnost zůstávají otevřené. T5 a přijetí M2 zůstávají otevřené.

## Lokální kontrola 30. prosince

Ve zdrojích je 72 dimenzí, 114 měr a 38 kostek. Databázovou vazbu má 36 kostek a deklarováno je 13 map. Kontrola odkazů nenašla chybějící položku. Kostky `sales` a `plan` zůstávají bez vazby. U spojení dokladu s řádky je třeba ověřit jednoznačnost zákazníka a dne i počty po spojení.
