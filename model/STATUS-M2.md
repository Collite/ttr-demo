# M2 — analytický model: stav integrace

Tento přírůstek je příprava migrace, nikoli formální schválení M2 ani certifikace čtečky. Pilot a historie používají shodné definice, ale jejich vstupy, snímky a lokální identifikátory řádků se nesmějí slučovat.

## Rozsah

- Aktivních je 14 analytických souborů a deset souborů fyzických vazeb. Obsahují 36 cubeletů, 70 dimenzí, 104 měr, 18 domén, šest map a tři hierarchie; 34 vazeb cubelet–databáze a šest mapovacích vazeb. Tyto počty se týkají návrhu M2, nikoli samostatně funkčního modelu v tomto stromu: část databázových deklarací dodává společná integrace M1.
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
- Jako první následné ověření po samostatném povolení porovnat syntetický souhrn `refunds` přes připnutou řízenou čtečku s referenčním SQL a ověřit NULL, rozlišené počty, zdroj i odmítnutí nepovoleného přístupu. Vratky nejsou důkazem fyzického příjmu; výsledky pilotu a historie se neslučují. D89, nákladové a maržové míry zůstávají odloženy. Zápis není přijetím M2 ani potvrzením průchodu dotazu.
