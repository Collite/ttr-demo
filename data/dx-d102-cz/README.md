# DX-D102 Czech review fixture

This fixture covers the isolated HL-2040 v1 profile. Its document and two expected rows come from the frozen PX demo pack `dx-pack-hartland-mini/v0.11.2`. The rehearsal reads the canonical `golden/mini-gold-v1/records/review.rows.json` from that pack and verifies its SHA-256. It uses synthetic integer IDs to test provenance transport while the oracle continues to use symbolic annotation IDs.

| Boundary | Contract |
| --- | --- |
| Record ETL | Dedicated `dx_d102_writer` connection to `hartland_cz` with `search_path=px_write,pg_catalog`. The frozen unqualified `review`, `item`, and `customer` mapping resolves within `px_write`. |
| Stable row identity | `row_id` is the record-etl SHA-256 of canonical JSON for `[entity, subject, Decision.chosen]`. Both tables use it as their single primary key. `review_id` is the writer's generated surrogate. |
| Query and Hermes | Fixture database `hartland_cz`, fixture role `dx_d102_reader`, and physical row reference `px_read.review`. Served callers and connection policy belong to estate configuration. |
| Provenance | Record ETL stores `bigint[]` in `px_write.review`. The trigger copies row fields, JSONB `annotation_refs`, and `consolidation_run` in the same transaction. The Query PostgreSQL adapter carries JSONB as JSON text. |

`model/review.ttrm.fixture` and `model/modeler.toml` are the proposed isolated read model. Stage them in a fresh directory for a local native Metadata filesystem source.

```sh
scratch="$(mktemp -d)"
bash data/dx-d102-cz/stage-metadata.sh "$scratch/metadata-source"
```

Set the local filesystem source's path to `$scratch/metadata-source`. Its root contains `modeler.toml` and `reviews/review.ttrm`. The `reviews/` directory matches the model's declared package for native Metadata's strict swap. Served registration and the caller's Query policy require separate review. The standard Hartland model and PX pack load from their existing paths.

`apply.sql` expects the two database roles to exist and is run by the owner of the fixture. The schemas and grants are dedicated to this profile. For rollback, stop new ETL dispatches and drain in-flight transactions before removing the fixture. `rollback.sql` drops only its named objects and uses PostgreSQL's default restrictive drop behavior.

Rehearse with the existing socket-only disposable PostgreSQL harness.

```sh
bash data/dx-d102-cz/test-local.sh /path/to/frozen/review.rows.json
```
