# M3 — český slovník: příprava migrace

Deset souborů přidává 324 českých termínů pro entity a míry. Tři pojmy závislé na odložených ukazatelích nákladů a marže zůstávají v [návrhu měr](lexicon/cs/measures.ttrm.wip). Při vyhledávání je nutné rozlišovat město od okresu a kampaň od promoce. Přijetí dvanácti původních otázek i přezdívek SKU zůstává otevřené.

Pilotní členové v `members/pilot/` zůstávají beze změny. Simulované historické členy uchovává `members/history/*.ttrm.wip`, včetně konkurentů, odděleně od pilotu. Deset historických souborů obsahuje 1003 definic bez duplicitních identifikátorů uvnitř historie; 1000 identifikátorů se shoduje s pilotem či aktivním slovníkem a 25 tvarů směřuje na různé cíle. Historie a pilot se nesmějí aktivovat zároveň. Kontrola běžných vzorů přístupových údajů, e-mailů a absolutních lokálních cest nenalezla shodu; nejde o úplný důkaz nepřítomnosti citlivých údajů. Soukromé nebo živé provozní údaje nejsou záměrnou součástí tohoto simulovaného výstupu.

`members/pack.ttrm.wip` také neaktivovat: tři názvy a výrazy se kryjí s aktivním `members/pack.ttrm`, ale mají jiné cíle. Rozhodnout správné mapování a aktivovat jen jednu variantu. Po integračním sestavení ověřit loaderem i resolverem cíle, české tvary, víceznačnosti a dvanáct otázek. Bez toho není správnost odpovědí prokázána.

Při sestavení se objevilo 58 upozornění na shodný název pro tentýž cíl a 437 hlášení o kolizích výrazů. Pět hlášení o kolizích se týká přidaných termínů včetně výrazu „plány návštěv“. Ostatní míří na stávající seznamy členů, některé v obou směrech. Při ukázkách je třeba rozlišit například obec Modřice od distribučního centra a ověřit, který objekt resolver vybral.

## Pilotní ukázky

Zvlášť ověřit, zda se ve scéně zásob rozliší centrum Modřice a město Modřice. Pro reklamace oddělit stížnost na kvalitu od řádku žádosti o vrácení. Zdrojové tvary jsou v `lexicon/cs/members/site.ttrm`, `lexicon/cs/members/pilot/mesta.ttrm` a `lexicon/cs/entities.ttrm`. Shoda textu ještě neověřuje výběr správné entity.
