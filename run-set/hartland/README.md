# Hartland CZ: offline demo

Start with the [nine story kits](stories/index.html). Each includes a printable story and presenter sheet, an annotated PostgreSQL script and a self-contained pandas notebook. See the [usage guide](stories/README.md).

Keep the whole `run-set/hartland/` directory together. The story pages link to the demo and the data notice in their parent directory. The model archive does not include these presentation files. From the repository root, `just hartland-run-set-test` checks the offline links, notebook structure, SQL copies and table shapes without executing a notebook or connecting to a database.

[Czech story tables](pilot-stories.cs.json) contains the optional version 1 display payload for Studio. It contains only simulated aggregates and narrative text. Loading it in Studio requires a separately reviewed configuration and a compatible server. Keep account information, access settings and credentials out of this directory.

Open `Hartland.html` in a browser with JavaScript enabled. The nine scenes are self-contained and use no server, login, network or external assets. `Presenter.md` supplies the scene route and evidence limitations. `prompts/cs/business-guidance.md` is a curated Czech interpretation excerpt, included as reference text; it is not an executable agent.

The figures are precomputed aggregates from the 2024–2025 pilot simulation. They are not live queries, a deployed model, verified agent answers or evidence of real business events. The FIFO trace is synthetic; promotion uplift is simulated demand before pricing, not proven causation or financial return. Media purchases are simulated. See the presenter notes for cutoff, partial-week and other limits.

Hartland-authored source material carries the MIT licence in `LICENSE`. The simulation database derives from OpenStreetMap and is described by its source as an ODbL 1.0 derivative database, with individual contents under DbCL 1.0. OpenStreetMap data: © OpenStreetMap contributors. Preserve this notice when sharing a produced work. Other public source attribution may also apply; see `NOTICE.md`.

The pilot database is supplied separately. Publish the exact pilot archive locations and SHA-256 digests with this example. See [data terms](../../LICENSE-DATA.md) and [public sources](../../data/reference/SOURCES.md). © OpenStreetMap contributors. Zdroj: ČSÚ.
