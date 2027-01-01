# Hartland · stav českého modelu

Jediným kořenem modelu je tento adresář. Pro ukázky používáme [pilotní data](../pilot/README.md) za roky 2024–2025. Historické identifikátory a výsledky do pilotu nepřenášíme. Původní česká ani americká varianta není náhradním zdrojem.

**30. prosince 2026.** Lokální kontrola nástroji 0.21.1 načetla 155 zdrojů bez chyb. Index balíčků, slovník a snímek jsme vygenerovali ze stejných zdrojů. Soubory s příponou `.wip` se nenačetly. Překlad dotazů, práva čtenářů a shodu odpovědí se zdrojovými daty je třeba ověřit zvlášť. Ukázky ve Studiu používají dříve připravené souhrny.

| Vrstva | Co přibylo | Co zbývá před přijetím |
|---|---|---|
| [M1 · data a vztahy](STATUS-M1.md) | České názvy a popisy, vyhledávání podle jména či kódu, vazba návštěvy na objednávku, denní krytí a epizody výpadku, materiál zápůjček a souhrn řádků žádostí | Doložit fyzické zdroje, překlad, viditelnost řádků a shodu dotazů s referenčními výsledky. Hodnocení S5 je rozpracované. |
| [M2 · analytika](STATUS-M2.md) | Hlavičky a řádky objednávek zvlášť, vazby zákazníka, prodejny a kalendáře, počty známých identifikátorů vratek a dokladů | Ověřit seskupování a chybějící klíče. Prodej a obecný plán nemají aktivní vazbu. Náklady a marže závislé na D89 zůstávají odložené. |
| [M3 · slovník](STATUS-M3.md) | České výrazy pro nová pozorování a míry, plán a výhled, prodejní balení a místa | Ověřit výběr cíle při nejednoznačnosti. Historické členy ponechat oddělené od pilotu. |
| [M4 · koncepty](STATUS-M4.md) | Životní cyklus zákazníka k zadanému dni, evidovaná pověření pracovníků, počet kusů a poslední zaznamenané doručení a vazba návštěvy na objednávku | Ověřit překryvy a otevřené intervaly. Pověření zaměstnance samo neurčuje přístup uživatele. Skupina snímků bez spolehlivého klíče zůstává v návrhu. Chybějí vazby rolí a hodnoty některých parametrů. |
| [M5 · agent](STATUS-M5.md) | [Dvanáct historických otázek H–L](../design/drafts/h-l/README.md), tři případy rozsahu a šest detektorů. Samostatně dvanáct otázek k devíti pilotním ukázkám a české doplňující otázky. | Doložit očekávané řádky, oprávnění a způsob načítání oblasti a pokynů. Návrhy zůstávají neaktivní. |

## Jak číst výsledky

- Objednaný objem může zahrnovat i zboží zdarma. O dodání, fakturaci a úhradě rozhodují další záznamy.
- [Souhrn vratek](er/return-request-outcomes.ttrm) rozlišuje řádky, známé identifikátory řádků a chybějící klíče. Stav „uhrazeno“ na řádku žádosti nestačí k určení počtu plateb.
- [Denní snímek](er/stock-cover-observations.ttrm) a [epizoda výpadku](er/stock-episode-observations.ttrm) mají odlišné časové jednotky. Uložený den ukončení už do epizody nepatří.
- Když chybí oprávnění, dotaz se odmítá. Když oprávněnému uživateli chybí zdrojové pozorování, hodnota zůstává neznámá. Nulu lze uvést jen tam, kde ji podklady skutečně dokládají.

## Zdroje a ověření

Modelové zdroje mají koncovku `.ttrm` nebo `.ttr`. Rozpracované návrhy končí na `.wip` a zůstávají u příslušných zdrojů. Zakomentované části nemají účinek. Přítomnost deklarace nezaručuje dostupnost pohledu, oprávnění ani správnost výsledku. [Poznámky k ukázkám](../run-set/hartland/Presenter.md) popisují pilot.

Při následném ověření je potřeba společně obnovit index balíčků, slovník a snímek. Shodu s připnutými nástroji kontrolují `just load-model`, `just check-model`, `just check-lexicon` a `just check-cn-hygiene`. Sady `just verify-model`, `just verify-prompts` a `just hartland-run-set-test` pokrývají místní kontroly. Přijetí jednotlivých fází vyžaduje samostatné ověření v cílovém prostředí.
