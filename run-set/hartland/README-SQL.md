# Offline demo SQL

The [integrated pilot loader](../../pilot/README.md) supplies the direct base tables and all five observation views. Its session settings are recommended for the full-size pilot. The smaller standalone projection remains an alternative.

This pack contains nine PostgreSQL queries for the scenes in `Presenter.md`. Queries preserve the D216 source; the loan query adds its missing final statement terminator. `sql/run.sql` includes them in scene order inside one read-only transaction and rolls it back. It sets a fixed search path and timeouts and stops on the first error. Start it from a **fresh** `psql` session that is already connected to a trusted, disposable PostgreSQL 16 pilot database, using `\i sql/run.sql` from this directory. The pack supplies no connection settings or credentials. SQL file inclusion is relative to the entrypoint.

This directory does **not** contain the source database, provider, schema or CSVs. The entrypoint does not create, load or repair them. It requires the caller's prepared `hartland` schema to expose compatible base tables and derived observation views. `pg_catalog`, followed by the trusted `hartland` schema, is used for name resolution; temporary relations come last. Do not use the script with an untrusted schema or a transaction containing other work. On an error, the script stops; close or roll back the failed session before reuse.

The queries use base records such as complaints, orders and order lines, SKU/product/product line, customers/stores, promotions/campaigns, visits, loans, stockout episodes and receipt/shipment records. They also require these separately supplied observation **views**, not ordinary base tables:

- `d207_fifo`: synthetic receipt-to-shipment allocations;
- `d207_attainment`: simulated pre-pricing promotion demand and completeness;
- `d206_stock_cover`: daily stock and forecast observations;
- `d214_media`: independently simulated media purchases;
- `d214_returns`: request-linked existing credit and refund evidence.

A schema with only the base tables is insufficient. The SQL does not prove that the views were built from the same world or that the provider and model resolve correctly. The source inputs are the private 2024–2025 pilot, not a live system; use only a matching, independently prepared copy. View values and missing rows retain the limitations described in `Presenter.md`: synthetic FIFO does not establish physical batch identity; uplift is not causal or booked revenue; the last winter week is partial; payment receipt date proxies application date; and the projected credit and refund records must not be added to their source events. The SQL does not demonstrate physical intake, replacement shipment, financial return, rights enforcement or a deployed agent.

The pilot database is supplied separately. Publish the exact pilot archive locations and SHA-256 digests with this example. See [data terms](../../LICENSE-DATA.md) and [public sources](../../data/reference/SOURCES.md). © OpenStreetMap contributors. Zdroj: ČSÚ.
