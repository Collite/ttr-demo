# M3 — český slovník: příprava migrace

Před doplněním z 30. prosince přibylo v deseti souborech 324 českých termínů pro entity a míry. Tři pojmy závislé na odložených ukazatelích nákladů a marže zůstávají v [návrhu měr](lexicon/cs/measures.ttrm.wip). Při vyhledávání je nutné rozlišovat město od okresu a kampaň od promoce. Přijetí dvanácti původních otázek i přezdívek SKU zůstává otevřené.

Pilotní členové v `members/pilot/` zůstávají beze změny. Simulované historické členy uchovává `members/history/*.ttrm.wip`, včetně konkurentů, odděleně od pilotu. Deset historických souborů obsahuje 1003 definic bez duplicitních identifikátorů uvnitř historie; 1000 identifikátorů se shoduje s pilotem či aktivním slovníkem a 25 tvarů směřuje na různé cíle. Historie a pilot se nesmějí aktivovat zároveň. Kontrola běžných vzorů přístupových údajů, e-mailů a absolutních lokálních cest nenalezla shodu; nejde o úplný důkaz nepřítomnosti citlivých údajů. Soukromé nebo živé provozní údaje nejsou záměrnou součástí tohoto simulovaného výstupu.

`members/pack.ttrm.wip` také neaktivovat: tři názvy a výrazy se kryjí s aktivním `members/pack.ttrm`, ale mají jiné cíle. Rozhodnout správné mapování a aktivovat jen jednu variantu. Po integračním sestavení ověřit loaderem i resolverem cíle, české tvary, víceznačnosti a dvanáct otázek. Bez toho není správnost odpovědí prokázána.

Při sestavení se objevilo 58 upozornění na shodný název pro tentýž cíl a 437 hlášení o kolizích výrazů. Pět hlášení o kolizích se týká přidaných termínů včetně výrazu „plány návštěv“. Ostatní míří na stávající seznamy členů, některé v obou směrech. Při ukázkách je třeba rozlišit například obec Modřice od distribučního centra a ověřit, který objekt resolver vybral.

## Pilotní ukázky

Zvlášť ověřit, zda se ve scéně zásob rozliší centrum Modřice a město Modřice. Pro reklamace oddělit stížnost na kvalitu od řádku žádosti o vrácení. Zdrojové tvary jsou v `lexicon/cs/members/site.ttrm`, `lexicon/cs/members/pilot/mesta.ttrm` a `lexicon/cs/entities.ttrm`. Shoda textu ještě neověřuje výběr správné entity.

## Zdrojové doplnění 30. prosince

České termíny nyní popisují rozdíl mezi opakovaným cyklem návštěv, jednotlivou plánovanou návštěvou a uskutečněnou návštěvou. Stížnost, hlavička žádosti o vrácení a její položka mají oddělené popisy a přesnější tvary. Rozpočtované míry a výhled mají doplněné kvalifikované výrazy; samotný „plán“ neurčuje verzi ani neprokazuje existenci obecného součtu plánu.

U distribučního centra Modřice zdroj výslovně upozorňuje na shodu s názvem obce. Dosavadní tvary obou členů zůstávají zachovány; pouhé „Modřice“ proto stále vyžadují rozlišení podle kontextu nebo dotaz. Dokumentované přezdívky „klasik“, „zlatý kafe“ a „trojka“ zůstávají u výrobků. „Velká sklenice“ označuje formát balení, nikoli sama o sobě jedno SKU ani doloženou gramáž: výběr konkrétní položky zůstává otevřený spolu s neaktivním alternativním mapováním balení. Historie zůstává oddělená a neaktivní.

České skloňování, dvanáct otázek a vazby přezdívek na SKU čekají na ověření resolverem. Míry nákladů, marže a obecného plánu zůstávají neaktivní. Hodnotové štítky patří ke kódovaným atributům ER a jejich úplnost zůstává k ověření v integrační fázi.

## Souhrn žádostí a počty identifikátorů

Zdroj `lexicon/cs/return-outcomes-261230.ttrm` doplňuje termíny souhrnu požadovaných řešení z [modelu žádostí](er/return-request-outcomes.ttrm) a šesti měr z [modelu vratek](md/d214-observations.ttrm). Odděluje zdrojové řádky od různých známých řádků žádostí, opravných faktur, dobropisů, vratných a původních plateb. Prázdné klíče a stavy zůstávají neznámé; opakovaný identifikátor není další doklad či platba. Stav ani požadované řešení nedokládá fyzické vyřízení. Časová hranice a dostupnost vstupu zůstávají k ověření, žádné datum ani částka se nedoplňují.

Obě změny jsou součástí společného lokálního sestavení.

## Lokální kontrola 30. prosince

Ve 32 souborech je 1 745 termínů. Sestavený slovník má 3 507 položek. „Plány návštěv“ teď označují plánované návštěvy. Pro opakování slouží „cyklus návštěv prodejny“. „Modřice“ mají dva cíle. Výrazy „distribučního centra Modřice“ a „města Modřic“ mají každý jediný cíl. Jde o shodu tvarů ve slovníku. Výběr za běhu v celých větách a oprávnění zůstávají k ověření.
