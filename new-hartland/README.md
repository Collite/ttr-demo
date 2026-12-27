# New Hartland · Czech FMCG demo

Start with the [nine scenes](run-set/new-hartland/Hartland.html) and [presenter notes](run-set/new-hartland/Presenter.md). The numbers come from a simulated 2024–2025 pilot. A separate [read-only SQL pack](run-set/new-hartland/README-SQL.md) uses a PostgreSQL 16 rehearsal projection. Physical receipts for returns and replacement dispatches are unconfirmed. Recorded campaign purchases and budget are separate.

The model and generated lexicon include the direct entity layer and five pilot observation views. The [PostgreSQL 16 loader and offline deployment recipe](pilot/README.md) combine the full pilot tables with those observations so all nine scenes can run without supplying files at query time. The conceptual and analytical extensions are still under preparation. The demo projection does not supply all the fields and tables of the direct model. It must not be used as its runtime database.

This is an isolated source candidate. No active service or account configuration is included. Access must be configured and verified separately. Keep the existing automation, dashboard, report and workflow readers on their previous compatible release until migrated. Keep the finance agent out of this switch.

© OpenStreetMap contributors. Zdroj: ČSÚ. [Data terms](LICENSE-DATA.md) and [source attribution](data/reference/SOURCES.md).

## Release layout

This directory stages the future Czech root without changing any active Git consumers. It includes 42 direct model sources, the employee name query, nine pilot member lists and three observation model files. Use the same revision of the model, package index, model snapshot and lexicon. Keep the two compressed files together. Never merge history members with pilot members.

The original nine-scene dump is a separate, read-only projection of 24 base tables and five frozen observation outputs. After restoring to a new empty PostgreSQL 16 rehearsal database, have its owner refresh planner statistics before running the SQL as a user with read-only access. No privileged connection strings are stored here.

The demo reads existing credit and refund evidence. Public checkout alone cannot establish a physical return or a replacement shipment. For publication include the pilot archive checksums, distribution links and accompanying notices. See [delivery notes](data/DELIVERY.md).


## Checks and boundaries

[Data archive manifest](data/release.json) lists the separate release candidates and their checksums. The SQL pack was replayed on the restored pilot projection as a read-only role. All nine scenes matched 877 individual comparisons. This verifies the demonstration outputs, not the live reader or authorization model.

Strict loading on the 0.21.1 source toolchain accepted 55 source files. The lexicon and model snapshot hashes agree. The compiler reported 432 potential naming collisions, including overlapping town and district names, SKU names, and promotion or campaign names. Use explicit identifiers and the saved SQL examples. Free-text routing still needs review. The isolated pilot reader served all 72 new attributes. A consumer switch and external authorization require separate verification.
