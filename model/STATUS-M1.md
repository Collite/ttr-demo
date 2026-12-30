# M1 — stav konsolidace

Součástí českého modelu je 94 přímých entit, 739 atributů a 193 vztahů. Pět pozorovacích pohledů přidává 72 atributů a 22 vztahů. Definice v souborech `.ttrm` jsou součástí modelu. Použití dotazu vyžaduje odpovídající fyzická data a oprávnění.

- Doplněno 17 deklarací databázových pohledů, 176 entit, dotazů a relací ER a 166 vazeb er2db. Duplicitní deklarace a vazby ke stávajícím pilotním zdrojům se nepřidávají. U `campaign_cost` zůstává současný text #214; starší návrh má odlišný popis.
- Podklady `policies.ttrm.wip` nejsou funkční pravidla ani granty. Mapování ověřené identity, okamžik platnosti, rozsahy rolí, NULL, přímé přístupy a oddělení cache vyžadují rozhodnutí a vynucení s výchozím zákazem. Samotné načtení návrhů přístup nechrání.
- Pohledy D208, D209 a D212 závisí na zdrojích `nh_input`; před použitím je nutné dodat a prověřit odpovídající poskytovatele, oprávnění a vazby. Ostatní dotazy a relace vyžadují kontrolu schématu, klíčů, časové platnosti, násobení řádků a překladu připnutým čtečem.
- Popisné dotazy ukazují týdenní objednávky S1, simulovaný nárůst u TV promocí S2, akvizici S3, pozorované pořadí řad S4 a cíle promocí S6. Neobsahují klíče pro hodnocení. Detektory zůstávají bez certifikace. S5 nemá dodanou certifikovanou běžnou definici; S6 zde obsahuje pouze podpůrný přehled cílů, hlavní výpočet zůstává držen. Porovnání s referenčními SQL, pokrytí všech šesti detektorů a případy obou světů zůstávají otevřené. Chráněné odpovědi a scorer nejsou součástí tohoto přírůstku.
- Prvním kandidátem na ověření je [krytí zásob](er/stock-cover.ttrm). Ověřit překlad na fyzické sloupce tabulky `stock_day`, vazby SKU, centrum a kalendář i viditelnost řádků.
- Zbývá opravit čtení vázaného obchodního dotazu v připnuté čtečce, doplnit vyhledávání podle jména a majetku a ověřit čtení všech vazeb a izolaci hodnotitelských dat.

## Devět ukázek — vazby a další ověření

- Všechny fyzické tabulky a pohledy pojmenované devíti pilotními SQL mají deklaraci v `model/db` a pilot jim přiděluje čtení. Jde o široké čtení pilotního poskytovatele, nikoli o důkaz řízeného přístupu k devíti souhrnům ani o průchod dotazu modelem.
- `chrudim` vyžaduje spojení stížností, zásilek, míst a simulovaného FIFO s příjmem; `stock` spojuje denní pozorování se samostatnou epizodou výpadku. `targets` přidává ke splnění promoce kampaň a simulované nákupy médií. Existující jednotlivé vazby samy tyto výstupy nedokazují.
- `season` potřebuje po týdenním souhrnu ještě sezonní průměry; `tv` má popisný dotaz stejného tvaru, jeho překlad však nebyl ověřen. `stores` potřebuje výběr prodejen, pořadí a zachování shod; existující popisný dotaz má jiné zrno výstupu.
- `visits` vyžaduje rozlišené návštěvy a existenci objednávky ke stejnému zákazníkovi a dni; `loans` spojuje zápůjčku s inventářem a materiálem a počítá medián i neznámé stavy; `refunds` potřebuje podmíněné a rozlišené počty nad řádkovým pozorováním. Fyzické názvy sloupců nelze bez převodu zaměnit za názvy atributů ER.
- Definice pěti modelových pohledů čtou `nh_input`, zatímco pilot zpřístupňuje pohledy `hartland` a vnitřní schéma ponechává soukromé. Před závěrem o oprávněních je nutné zjistit, zda čtečka vybírá publikovaný pohled, nebo rozvine jeho definici. Návrhy politik zůstávají neaktivní.
- Nejmenší další krok po samostatném povolení ověření: na syntetickém pilotu porovnat `refunds` přes připnutou řízenou čtečku s referenčním SQL, včetně NULL, rozlišených počtů, skutečně emitovaného zdroje a odmítnutí nepovoleného přístupu. Žádná z devíti ukázek tímto zápisem neprošla přijetím.
