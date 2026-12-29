# Hartland · stav českého modelu

Jediným kořenem modelu je tento adresář. Pro ukázky používáme [pilotní data](../pilot/README.md) za roky 2024–2025. Historické identifikátory a výsledky do pilotu nepřenášíme. Původní česká ani americká varianta není náhradním zdrojem.

| Vrstva | Co obsahuje tato revize | Co zbývá |
|---|---|---|
| [M1 · data a vztahy](STATUS-M1.md) | Přímý model, pozorování a rozšířené deklarace pohledů, vazeb a dotazů | Doplnit potřebné zdroje, ověřit čtení, oprávnění a detektory. Návrh pravidel nepřiděluje práva. |
| [M2 · analytika](STATUS-M2.md) | 36 cubeletů, 34 vazeb včetně pěti pozorovacích pohledů | Ověřit zrno a součty. Obecný plán a prodej nemají aktivní vazbu. Náklady a marže závislé na D89 zůstávají odložené. |
| [M3 · slovník](STATUS-M3.md) | Česká terminologie a členové pilotu | Vyřešit kolize výrazů a ověřit odpovědi. Alternativní a historické seznamy zůstávají mimo snímek. |
| [M4 · koncepty](STATUS-M4.md) | 479 konceptů, z toho 435 s vazbou na ER | Doplnit 44 nenavázaných konceptů a ověřit časové podmínky, role a parametry. |
| [M5 · agent](STATUS-M5.md) | Stávající české pokyny a příklady stížností. Návrh obsahuje dvanáct otázek k devíti ukázkám SQL a samostatnou sadu dvanácti otázek H–L. | Ověřit oblast, oprávnění, načítání pokynů a odpovědi před zapnutím návrhů. |

## Jak číst stav

Snímek zahrnuje pouze soubory s koncovkou `.ttrm` nebo `.ttr`. Rozpracované návrhy končí na `.wip` a zůstávají u příslušných zdrojů. Zakomentované části nemají účinek. Aktivní deklarace sama nezaručuje dostupnost pohledu, oprávnění ani správnost výsledku. [Ukázky](../run-set/hartland/Presenter.md) používají předpočítané souhrny.

Při změně modelu obnovte společně index balíčků, slovník a snímek. Shodu s připnutými nástroji kontrolují `just load-model`, `just check-model`, `just check-lexicon` a `just check-cn-hygiene`. Sady `just verify-model`, `just verify-prompts` a `just hartland-run-set-test` pokrývají místní kontroly. Přijetí jednotlivých fází vyžaduje samostatné ověření v cílovém prostředí.
