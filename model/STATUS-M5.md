# M5 · rozpracované zdroje českého agenta

Od 30. prosince obsahuje [sada H–L](../design/drafts/h-l/README.md) neaktivní strukturované návrhy všech 12 původních otázek, tří případů rozsahu a šesti historických detektorů. Každý případ uvádí neověřené závislosti; historické zadání a syntetický pilot se nesměšují. Doplněn návrh českého výkladu o zrno vratek a neznámé TV řádky. Nejde o spustitelný korpus, ověřené výsledky, politiku, identity ani přijetí; kontroly a testování zůstávají otevřené.

Pilotní a historický vstup D214 mají shodné zdroje agenta. Aktivní `agents/hartland.yaml`, český plánovací prompt a dva příklady stížností už v této větvi existují; nepřepisujeme je ani znovu nevytváříme roli nebo finančního agenta.

`model/er/area.ttrm` deklaruje oblast `hartland` s jediným balíčkem `hartland`. Podle D-655 má Metadata v `ResolveArea` vrátit přesně `[hartland]` a `GetModel` má použít tento seznam. Manifest `generated/resolved-packages.json` má po regeneraci v T5 uvést rekurzivní seznam `[hartland, hartland.automation, hartland.worlds]`.

Vedle těchto zdrojů jsou připraveny neaktivní návrhy:

- `agents/golem/shems/golem-hartland/shem.yaml.wip` obsahuje všech dvanáct původních českých otázek H–L, české protipříklady a podmíněný popis dostupnosti. Je to neaktivní návrh, nikoli prokázaná dostupnost agenta, odpovědí, zdrojů či práv. Pilotní otázky zůstávají odděleně v `questions.cs.yaml.wip`.
- `agents/golem/shems/golem-hartland/prompts/cs/vyklad.md.wip` shrnuje zrno a omezení ukázky bez přidělování práv. Před aktivací je nutné ověřit, zda jej cílový konzument načítá a zda se nepřekrývá s již aktivním promptem.
- `agents/golem/shems/golem-hartland/questions.cs.yaml.wip` obsahuje dvanáct českých otázek včetně dvou dotazů na příjemky v Modřicích a rozlišení 40 stížností od 41 vazeb s odkazy na veřejné SQL scény a podmínkami výkladu. Je to návrh otázek, nikoli spustitelný H-L korpus, certifikovaná očekávání nebo příslib cesty FAST.
- `agents/golem/shems/golem-hartland/questions-hl.cs.md.wip` uchovává všech dvanáct původních otázek H–L odděleně od dvanácti pilotních otázek. Každá je označena jako neověřená s prvními závislostmi.
- `prompts/cs/spolecnost.md.wip` a `prompts/cs/pristup.md.wip` zachovávají obecný kontext společnosti a zamýšlený význam rozsahů bez přiřazení osob či práv. Rozšířený `prompts/cs/vyklad.md.wip` zachovává další významové podmínky cen, poptávky a pohledávek.

V pilotu a historii se liší data, časový rozsah a identifikátory; shoda textu agentů nedovoluje přenášet výsledky ani počty mezi světy. Scény jsou izolovaná simulace a SQL projekce nepokrývá celé ER. Před použitím jakékoli otázky je nutné nezávisle ověřit dostupnost polí a vazeb, datum, jednotky, zdroj, výsledné řádky a oprávnění. Přístup při chybějícím či neověřeném rozsahu zůstává uzavřen.

Pro přijetí T2 zbývá ověřit načtení oblasti `hartland` ze správného modelového zdroje a schválené revize. Na aktuálních pinech je třeba potvrdit přesný seznam balíčků z `ResolveArea` a ověřit očekávané entity a vazby v `GetModel`. Současná `kustomization.yaml` balí aktivní `shem.yaml` a `prompts/cs/intent.yaml`, nikoli soubory `.wip`; případné zapojení návrhu Shemu a dalších promptů potřebuje samostatné rozhodnutí a odpovídající podporu konzumenta. Dále chybí ověřené mapování a vynucovaná práva celého řetězce, načítání lexikonu, podporovaný formát českého korpusu a nezávislé ověření agenta a jeho odpovědí. Výběr oblasti nenahrazuje autorizaci. Původních dvanáct otázek zahrnuje dosud nedostupné míry a historické období; nejsou automaticky nahrazeny pilotními výsledky. Účty, role, finanční agent, vytvoření práv a živé nasazení nejsou součástí tohoto návrhu.

Bezpečná integrace textových návrhů je možná až po kontrole veřejnosti obsahu a schválení příslušného konzumenta; pouhé odstranění přípony `.wip` by zapnulo jiný obsah a samo o sobě neověří oprávnění ani správnost. Ostatní textové návrhy zůstávají neaktivní.

## Lokální kontrola 30. prosince

Všech 21 návrhů H–L je neaktivních a mají různé identifikátory. Kontrola struktury pokrývá dvanáct otázek, tři případy přístupu a šest detektorů. Přesné názvy dotazů `story_s3`, `story_s5` a `story_s6` v modelu chybějí. Dvanáct pilotních otázek odkazuje na existující soubory SQL. Spuštění agenta, odpovědi a oprávnění se teprve musí ověřit.
