# M4 – konceptuální model: pracovní stav

Model zahrnuje jedenáct souborů konceptů a pět souborů vazeb. [Návrh parametrů](cn/parameters.ttrm.wip) je mimo načítaný model. Neobsahuje schválené hodnoty a patří k jinému typu modelu.

## Úpravy podle diagnostiky 0.21.1

- Pět podmínek rolí, které gramatika v těle role nepodporuje, zůstává jako komentovaný záměr. Pět odpovídajících vazeb na zaměstnance je také neaktivních: samotné přiřazení každého zaměstnance ke každé roli by podmínky nenahradilo.
- Čtyři neúplné intervaly mají známý počátek, nikoli schválený konec. Počátky zůstávají popsané v komentářích; interval ani jeho konec se nevymýšlí.
- Tři varianty bez doloženého zdroje pro fázi zůstávají deklarované bez neprokázaného navázání.
- Dva parametry bez schválených hodnot zůstávají zakomentované; jejich hodnoty a použití vyžadují rozhodnutí.

Jde o odstranění nebo odložení zdrojů 14 původních diagnostik, nikoli o doložení ekvivalentního chování. Neaktivní části vyžadují samostatné dokončení a ověření.


Patnáct cílových entit, které chyběly v samotném pilotním modelu, doplňují deklarace M1. Skutečné čtení a oprávnění je nutné ověřit pro každou vazbu.

## Navazující kontrola časového základu

Integrovaná kontrola zjistila 38 chyb `cn/basis-mismatch`. U všech 38 definic je původní záměr `current_state` zachován v komentáři, nikoli jako aktivní tvrzení: definice nedokládají požadovaný tvar epizody obsahující `:as_of`. Původní podmínky zůstávají beze změny. Vynechání deklarace není důkaz časové platnosti a nesmí se vykládat jako její implementace; náprava vyžaduje doložené epizody nebo schválené jiné vyjádření. Intervaly ani mezní hodnoty nebyly doplněny odhadem.

V samostatné lokální kopii kombinovaných zdrojů s těmito návrhy proběhl `just cn-hygiene` s nástrojem 0.21.1: 0 chyb `cn/basis-mismatch`, celkem 0 nálezů stupně error a 44 nálezů stupně hygiene. Jde o výsledek statické kontroly nad danou kombinací, nikoli o běhové ověření, správnost časových významů nebo oprávnění. Závislosti uvedené výše popisují samostatný základ M4; jejich dostupnost v integrované kopii nenahrazuje ověření výsledného nasazení. Aktivace a přejmenování návrhů vyžadují navazující integraci a rozhodnutí o uvedených omezeních.

## Pilotní ukázky

Pro příjemky ověřit cestu zásilka a položka → simulované FIFO → příjemka. Čtyřicet jedinečných stížností odpovídá 41 dvojicím stížnost a příjemka. U zásob oddělit denní snímek 4. 4. 2024 od konce intervalu 5. 4. 2024. Deklarace v `cn/d208-observations.ttrm` a `cn/d209-observations.ttrm` samy neprokazují vyhodnocení vazby ani časových podmínek.
