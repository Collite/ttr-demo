# M1 — stav konsolidace

Součástí českého modelu je 94 přímých entit, 739 atributů a 193 vztahů. Pět pozorovacích pohledů přidává 72 atributů a 22 vztahů. Definice v souborech `.ttrm` jsou součástí modelu. Použití dotazu vyžaduje odpovídající fyzická data a oprávnění.

- Doplněno 17 deklarací databázových pohledů, 176 entit, dotazů a relací ER a 166 vazeb er2db. Duplicitní deklarace a vazby ke stávajícím pilotním zdrojům se nepřidávají. U `campaign_cost` zůstává současný text #214; starší návrh má odlišný popis.
- Podklady `policies.ttrm.wip` nejsou funkční pravidla ani granty. Mapování ověřené identity, okamžik platnosti, rozsahy rolí, NULL, přímé přístupy a oddělení cache vyžadují rozhodnutí a vynucení s výchozím zákazem. Samotné načtení návrhů přístup nechrání.
- Pohledy D208, D209 a D212 závisí na zdrojích `nh_input`; před použitím je nutné dodat a prověřit odpovídající poskytovatele, oprávnění a vazby. Ostatní dotazy a relace vyžadují kontrolu schématu, klíčů, časové platnosti, násobení řádků a překladu připnutým čtečem.
- Popisné dotazy ukazují týdenní objednávky S1, simulovaný nárůst u TV promocí S2, akvizici S3, pozorované pořadí řad S4 a cíle promocí S6. Neobsahují klíče pro hodnocení. Detektory zůstávají bez certifikace. S5 nemá dodanou certifikovanou běžnou definici; S6 zde obsahuje pouze podpůrný přehled cílů, hlavní výpočet zůstává držen. Porovnání s referenčními SQL, pokrytí všech šesti detektorů a případy obou světů zůstávají otevřené. Chráněné odpovědi a scorer nejsou součástí tohoto přírůstku.
- Prvním kandidátem na ověření je [krytí zásob](er/stock-cover.ttrm). Ověřit překlad na fyzické sloupce tabulky `stock_day`, vazby SKU, centrum a kalendář i viditelnost řádků.
- Zbývá opravit čtení vázaného obchodního dotazu v připnuté čtečce, doplnit vyhledávání podle jména a majetku a ověřit čtení všech vazeb a izolaci hodnotitelských dat.
