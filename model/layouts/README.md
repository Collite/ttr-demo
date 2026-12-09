# model/layouts — the served layouts

metadata — formerly `veles` (2026-06-13 → 2026-10), originally `ai-platform/infra/metadata`.

A layout is one named picture of a schema: the cards it shows and, optionally, where they sit. metadata serves every
`.ttrg` under `model/` as a layout (`/model/layouts`, `/model/layout?name=`). The Studio's Model page lists saved
layouts under **Custom**. The format is ttr-core's *Layout files* page
(<https://docs.tatrman.org/model/layout-files/>).

| file | layout | made by |
|---|---|---|
| `sales.ttrg` | `sales` — the four sales facts, the dimensions they all share above them, the channel-specific ones below | hand |

- **`.ttrg`, not `.yaml`.** metadata reads only the TTR form (a `.ttrg`, plus an optional `.ttrl` sidecar). The YAML form
  is what the Viewer's *Save as…* offers by default; save as **TTR** for a file that goes here.
- **Write what a layout writer writes:** refs as full qnames (`hartland.er.entity.item`, `hartland.db.dbo.item`),
  sorted alphabetically, integer positions, the graph named after the file. `tests/layouts.test.mjs` reads every file
  with the toolchain's own reader and writer and fails on anything else, and on two cards that overlap.
- **To arrange one:** open it in the Model page or the Viewer, drag the cards, *Save as…* TTR, replace the file.
- Studio computes agent views from `agents/*.yaml` and the model's area definitions.

Designed in `project/platform/features/studio/` (the Studio offering, ttr-demo contracts §6) and
`project/tatrman/features/viewer-layouts/` (the layout format).
