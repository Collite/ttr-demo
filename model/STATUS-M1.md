# M1 — stav konsolidace

Základ před rozšířením tvořilo 94 přímých entit, 739 atributů a 193 vztahů. Pět pozorovacích pohledů přidává 72 atributů a 22 vztahů. Definice v souborech `.ttrm` jsou součástí modelu. Použití dotazu vyžaduje odpovídající fyzická data a oprávnění.

- Doplněno 17 deklarací databázových pohledů, 176 entit, dotazů a relací ER a 166 vazeb er2db. Duplicitní deklarace a vazby ke stávajícím pilotním zdrojům se nepřidávají. U `campaign_cost` zůstává současný text #214; starší návrh má odlišný popis.
- Podklady `policies.ttrm.wip` nejsou funkční pravidla ani granty. Mapování ověřené identity, okamžik platnosti, rozsahy rolí, NULL, přímé přístupy a oddělení cache vyžadují rozhodnutí a vynucení s výchozím zákazem. Samotné načtení návrhů přístup nechrání.
- Pohledy D208, D209 a D212 závisí na zdrojích `nh_input`; před použitím je nutné dodat a prověřit odpovídající poskytovatele, oprávnění a vazby. Ostatní dotazy a relace vyžadují kontrolu schématu, klíčů, časové platnosti, násobení řádků a překladu připnutým čtečem.
- Popisné dotazy ukazují týdenní objednávky S1, simulovaný nárůst u TV promocí S2, akvizici S3, pozorované pořadí řad S4 a cíle promocí S6. Neobsahují klíče pro hodnocení. Detektory zůstávají bez certifikace. S5 nemá dodanou certifikovanou běžnou definici; S6 zde obsahuje pouze podpůrný přehled cílů, hlavní výpočet zůstává držen. Porovnání s referenčními SQL, pokrytí všech šesti detektorů a případy obou světů zůstávají otevřené. Chráněné odpovědi a scorer nejsou součástí tohoto přírůstku.
- Prvním kandidátem na ověření je [krytí zásob](er/stock-cover.ttrm). Ověřit překlad na fyzické sloupce tabulky `stock_day`, vazby SKU, centrum a kalendář i viditelnost řádků.
- Přímé fasety zákazníka, prodejny, řetězce, položky a okresu mají české názvy pole jména a kódu; vazby na uložené sloupce se nemění. U zaměstnance jsou samostatně pojmenovaná uložená pole jména a příjmení a kód. Existující projekce `employee_name` skládá celé jméno a zachovává klíč zaměstnance; shoda jména sama osoby neztotožňuje.
- Interní `asset_register` zůstává zdrojovou evidencí, která může být souhrnná. Jednotlivé kusy prodejního vybavení nabízí `pos_asset`; mezi oběma evidencemi není doložena přímá vazba. Zbývá opravit čtení vázaného obchodního dotazu, ověřit překlad jmenné projekce a vyhledávání, čtení všech vazeb a izolaci hodnotitelských dat.
- Přímé popisy objednávek, vratek, reklamačních požadavků, dokladů a plateb rozlišují hlavičku od řádku, požadované a skutečné plnění, datum splatnosti a přijetí platby i balení od kusů. Interní řádky odkazují na existující hlavičky; neznámá jednotka požadavku ani chybějící vazby se nedoplňují odhadem. Přístupová pravidla a výpočty se tím nemění.

## Co nově popisují zdroje z 30. prosince

| Otázka | Jak ji model vyjadřuje | Omezení |
|---|---|---|
| Ke které návštěvě je přiřazena objednávka? | [Obchodní návštěva](er/visit-order-observations.ttrm) se známým zákazníkem má příznak shody návštěvy, zákazníka, dne a zdroje objednávky. | Více odpovídajících objednávek nemá znásobit návštěvu. Vazba nedokládá příčinu, dodání ani fakturaci. |
| Jaké bylo krytí zásob a trval výpadek? | [Denní krytí](er/stock-cover-observations.ttrm) počítá snímky pro daný den, SKU a centrum. Hodnoty uvádí při jediném snímku. [Epizody výpadku](er/stock-episode-observations.ttrm) se počítají zvlášť. | Den ukončení leží mimo interval. Neúplný klíč dává neznámý počet, žádná shoda nulu. Jen jediná shoda dovoluje odkaz na epizodu. |
| Jaký druh vybavení byl zapůjčen? | [Materiál zápůjčky](er/pos-return-material-observations.ttrm) propojuje dostupný výsledek zápůjčky s kusem vybavení, druhem materiálu a jeho produktovou řadou. | Chybějící vazba zůstává prázdná. [Hodnocení umístění S5](er/s5-placement-quality.ttrm.wip) vyžaduje samostatné rozhodovací údaje. |
| Kolik řádků žádostí má daný stav? | [Souhrn D214](er/return-request-outcomes.ttrm) seskupuje podle požadovaného řešení včetně chybějícího. Odděluje všechny řádky, různé známé klíče řádků a řádky bez klíče. | Stav „neznámý“, chybějící stav a jiná hodnota mají vlastní počty. Rozmezí dat se týká vystavení otevřených řádků. Časovou hranici určuje zdroj. |

Přímé popisy rozlišují příjemku od výdeje, stížnost od vazby na položku a ceník od skutečné ceny. [České věty o rozsahu přístupu](../agents/golem/shems/golem-hartland/rights.cs.md.wip) jsou podmíněný návrh pro osm skupin. Před nasazením je třeba vyřešit identitu, čas platnosti, souběhy pověření a vynucení na všech cestách ke zdrojům. Žádné nové oprávnění nevzniklo.

Překlad, dostupnost vstupů a shoda těchto pozorování s pilotními dotazy dosud nejsou ověřené. Vratky mají fyzickou vazbu na publikovaný pohled hartland.d214_returns. Definici spravuje pilotní DDL. Audit potřebuje skutečný překlad připnutou čtečkou.

## Devět ukázek — vazby a další ověření

- Všechny fyzické tabulky a pohledy pojmenované devíti pilotními SQL mají deklaraci v `model/db` a pilot jim přiděluje čtení. Jde o široké čtení pilotního poskytovatele, nikoli o důkaz řízeného přístupu k devíti souhrnům ani o průchod dotazu modelem.
- `chrudim` vyžaduje spojení stížností, zásilek, míst a simulovaného FIFO s příjmem; `stock` spojuje denní pozorování se samostatnou epizodou výpadku. `targets` přidává ke splnění promoce kampaň a simulované nákupy médií. Existující jednotlivé vazby samy tyto výstupy nedokazují.
- `season` potřebuje po týdenním souhrnu ještě sezonní průměry; `tv` má popisný dotaz stejného tvaru, jeho překlad však nebyl ověřen. `stores` potřebuje výběr prodejen, pořadí a zachování shod; existující popisný dotaz má jiné zrno výstupu.
- `visits` vyžaduje rozlišené návštěvy a existenci objednávky ke stejnému zákazníkovi a dni; `loans` spojuje zápůjčku s inventářem a materiálem a počítá medián i neznámé stavy; `refunds` potřebuje podmíněné a rozlišené počty nad řádkovým pozorováním. Fyzické názvy sloupců nelze bez převodu zaměnit za názvy atributů ER.
- Pilot zpřístupňuje pohledy `hartland` a vnitřní schéma `nh_input` ponechává soukromé. Deklarace pohledu vratek popisuje jen publikované sloupce. Překlad musí potvrdit, že čtečka používá tento pohled. Návrhy politik zůstávají neaktivní.
- Nejmenší další krok po samostatném povolení ověření: na syntetickém pilotu porovnat `refunds` přes připnutou řízenou čtečku s referenčním SQL, včetně NULL, rozlišených počtů, skutečně emitovaného zdroje a odmítnutí nepovoleného přístupu. Žádná z devíti ukázek tímto zápisem neprošla přijetím.

## Lokální kontrola 30. prosince

Model má 146 entit ER. U 113 přímých vazeb odpovídá všech 975 mapování atributů deklaracím. V definicích pilotní databáze chybí pět cílových tabulek a dvanáct pohledů. Překlad a skutečnou dostupnost musí ověřit čtečka.

Devatenáct příkladů s umělými daty prověřilo předpoklady výpočtů. Denní pozorování zásob vrací jen dny se snímkem. Pro úplnou časovou řadu je třeba doplnit kalendář i dny bez snímku. U vratek rozlišujeme neznámý a prázdný stav. Při srovnání s pilotem se sčítají a časová hranice plateb se posuzuje zvlášť.
