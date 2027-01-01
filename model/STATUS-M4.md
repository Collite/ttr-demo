# M4 – konceptuální model: pracovní stav

Před doplněním z 30. prosince zahrnoval model jedenáct souborů konceptů a pět souborů vazeb. [Návrh parametrů](cn/parameters.ttrm.wip) je mimo načítaný model. Neobsahuje schválené hodnoty a patří k jinému typu modelu.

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

## Zdrojové doplnění 30. prosince

Pět fází životního cyklu zákazníka používá `basis: current_state` a podmínku, že uložená epizoda obsahuje požadovaný den. Vazba epizody na zákazníka a oba uložené krajní dny zůstávají dosavadní; chybějící epizoda se nevydává za jinou fázi. Dvě další vlastnosti prodeje připojují evidovaný počet kusů a případný den posledního zaznamenaného doručení objednávky. Den doručení není důkazem úplného doručení jednotlivého řádku.

Překlad a čtení zůstávají k ověření. Ostatní neprokázané časové podmínky, pět podmíněných rolí, neúplné intervaly a parametry zůstávají odložené; nepřiřazuje se výchozí hodnota ani konec. `sales` nadále závisí na ověření zdroje a oprávnění; D89 a #49 zůstávají pozastavené.

## Evidovaná pověření — zdrojový návrh

Doplněno sedm přímo navázaných vlastností `Assignment`: klíč pověření a zaměstnance a pět samostatných volitelných klíčů rozsahu. Pět fází na zaměstnanci popisuje existenci evidované epizody odpovídajícího druhu, jejíž uložené období obsahuje den předaný volajícím. Používají stávající vazbu zaměstnance a obě uložené meze; nový den, konec ani náhradní rozsah neurčují. Chybějící rozsah zůstává prázdný a překryvy se nerozhodují.

Jde o popis zdrojového záznamu, nikoli vazbu role, přiřazení oprávnění či řešení přístupu. Pět vazeb rolí zůstává neaktivních. Nové definice ani původní záměr nebyly přeloženy ani prověřeny; význam otevřeného konce a chování při chybějícím či překrytém rozsahu vyžadují následné ověření. D89 a #49 zůstávají pozastavené.

## Pozorování návštěv a denního krytí — zdrojový návrh

`VisitOrderObservation` a šest jeho vlastností jsou navázány na jedno způsobilé pozorování návštěvy a jeho uložené či odvozené atributy podle [modelu návštěv a objednávek](er/visit-order-observations.ttrm). Příznak existence objednávky nevytváří míru konverze ani nedokládá dodání nebo oprávnění. Model obsahuje potřebnou entitu ER i dotaz. Překlad dotazu a vyhledávání podle českých výrazů je ještě třeba ověřit v cílovém prostředí.

Skupinové denní pozorování krytí a jeho jedenáct vlastností a vazeb zůstávají v samostatných souborech `.ttrm.wip`. Zdroj připouští prázdný den, položku či centrum a nedeklaruje klíč agregátu. Není vyroben náhradní klíč, nevybírá se z duplicit a více snímků zůstává bez jednotlivých hodnot. Dosavadní `D209StockCover` zůstává odděleným řádkovým pozorováním s identitou v rámci zdrojového souboru; řádky různých světů ani běhů se neslučují.

M1 je součástí lokálního sestavení. Aktivace skupinového pozorování vyžaduje rozhodnutí o identitě a volitelnosti agregátu, ověření překladu připnutou čtečkou a zvláštní vyřešení oprávnění. Nejde o přijetí ani aktivaci WIP; D89 a #49 zůstávají pozastavené.

## Lokální kontrola 30. prosince

Kontrola nástrojem 0.21.1 uvádí 500 konceptů, z toho 456 s vazbou na ER a 44 bez ní. Žádná vazba neodkazuje do prázdna. U 49 definic chybí cesta k analytické vrstvě MD. Bez ukotvení zůstávají mimo jiné vlastnosti `applicable_price`, `promotion_period_uplift`, `hit_target` a `outstanding_at`. Při čtení pověření je třeba prověřit volitelnost oblasti, otevřené intervaly a překryvy.
