# M5 · rozpracované zdroje českého agenta

Pilotní a historický vstup D214 mají shodné zdroje agenta. Aktivní `agents/hartland.yaml`, český plánovací prompt a dva příklady stížností už v této větvi existují; nepřepisujeme je ani znovu nevytváříme roli nebo finančního agenta.

Vedle cílových souborů jsou připraveny pouze neaktivní návrhy:

- `agents/golem/shems/golem-hartland/shem.yaml.wip` rozšiřuje české příklady o otázky k offline pilotu. Nejde o prokázanou dostupnost agenta ani jednotlivých dotazů.
- `agents/golem/shems/golem-hartland/prompts/cs/vyklad.md.wip` shrnuje zrno a omezení ukázky bez přidělování práv. Před aktivací je nutné ověřit, zda jej cílový konzument načítá a zda se nepřekrývá s již aktivním promptem.
- `agents/golem/shems/golem-hartland/questions.cs.yaml.wip` obsahuje dvanáct českých otázek včetně dvou dotazů na příjemky v Modřicích a rozlišení 40 stížností od 41 vazeb s odkazy na veřejné SQL scény a podmínkami výkladu. Je to návrh otázek, nikoli spustitelný H-L korpus, certifikovaná očekávání nebo příslib cesty FAST.
- `agents/golem/shems/golem-hartland/questions-hl.cs.md.wip` uchovává všech dvanáct původních otázek H–L odděleně od dvanácti pilotních otázek. Každá je označena jako neověřená s prvními závislostmi.
- `prompts/cs/spolecnost.md.wip` a `prompts/cs/pristup.md.wip` zachovávají obecný kontext společnosti a zamýšlený význam rozsahů bez přiřazení osob či práv. Rozšířený `prompts/cs/vyklad.md.wip` zachovává další významové podmínky cen, poptávky a pohledávek.

V pilotu a historii se liší data, časový rozsah a identifikátory; shoda textu agentů nedovoluje přenášet výsledky ani počty mezi světy. Scény jsou izolovaná simulace a SQL projekce nepokrývá celé ER. Před použitím jakékoli otázky je nutné nezávisle ověřit dostupnost polí a vazeb, datum, jednotky, zdroj, výsledné řádky a oprávnění. Přístup při chybějícím či neověřeném rozsahu zůstává uzavřen.

Pro aktivaci návrhů chybí zejména definice oblasti `hartland`, ověřené mapování a práva pro celý řetězec, konzistentní načítání promptů a lexikonu, podporovaný formát českého korpusu a nezávislé ověření agenta a jeho odpovědí. Původních dvanáct otázek zahrnuje dosud nedostupné míry a historické období; nejsou automaticky nahrazeny pilotními výsledky. Účty, role, finanční agent, vytvoření práv a živé nasazení nejsou součástí tohoto návrhu.

Bezpečná integrace textových návrhů je možná až po kontrole veřejnosti obsahu a schválení příslušného konzumenta; pouhé odstranění přípony `.wip` by zapnulo jiný obsah a samo o sobě neověří oprávnění ani správnost. Aktivace žádného návrhu není tímto předáním provedena.
