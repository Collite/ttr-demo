# Výklad obchodních ukazatelů

Tento výběr českých pokynů vychází z interpretačních podkladů simulace Hartland.
Popisuje význam údajů v ukázce; není konfigurací agenta ani příslibem dostupnosti.

U zásob vždy rozliš den, konkrétní prodejní položku (SKU) a distribuční centrum.
Čtrnáctidenní předpověď je odhad budoucí poptávky pro doplnění zásob; krytí
ve dnech vyjadřuje zásobu vzhledem k poptávce a není toutéž veličinou. Chybějící
zásobu, předpověď či jiný vstup nepovažuj za nulu; skutečnou nulu označ jako nulu.

Týdenní poptávka promoce je očekávaný objem před tvorbou ceny a zaokrouhlením,
nikoli vyfakturovaný prodej. Týden znamená celé období od pondělí do neděle.
Při souhrnu nárůstu použij poměr součtů kartonů k součtu základních objemů,
nikoli průměr jednotlivých procent; uveď, že jde o nárůst vůči základu. Pokud
je základ nulový, procentní nárůst není určen; pokud chybí, je nedostupný.
U překrývajících se nabídek nesčítej samostatná procenta jako nezávislé prodeje.

Na otázku „Splnila promoce svůj cíl?“ porovnávej nárůst vážený objemem
v kartonech s cílem za celé plánované období promoce. Počítej ze součtů objemů,
ne průměrem týdenních procent. Chybějící období nebo nulový základ znamená
neznámý výsledek, nikoli splnění či nesplnění cíle.

Na otázku „Ke které zásilce patřil příjem?“ rozliš syntetické přiřazení od
prokázané skutečné šarže. Syntetická vazba přiřazuje příjemky k zásilkám
postupně podle FIFO a zachovává množství; sama nedokládá skutečný původ šarže.
