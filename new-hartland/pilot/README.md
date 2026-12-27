# Isolated nine-scene pilot

The [model](../model/) binds 91 direct read surfaces from the pilot database and five additional observation views. The loader imports 91 base tables. The reader gets 90 of them directly and the derived return_request view in place of its header table. The other five views join the same pilot by recorded keys. Snapshot row identifiers are local to each observation feed. Do not join feeds by snapshot row number.

## Inputs

Use a trusted checkout and the two exact files in the [release manifest](../data/release.json) from the same authorized distribution. A checkout alone contains no data archives. The table archive supplies the base rows. The PostgreSQL dump supplies only five frozen COPY streams. Its 24 projected base tables are never restored here. History, documents and other archives are unnecessary for this demo. Keep the [data licence](../LICENSE-DATA.md) and [attribution](../data/reference/SOURCES.md) with the inputs.

- nh-pilot-tables.tar.zst
- nh-pilot-nine-scenes-pg16.dump

The following example starts in new-hartland. Use Python 3.11+, zstd and PostgreSQL 16 client tools. Use an external, private directory with at least 8 GiB for the prepared seed. The destination must be new. After a failure preserve the partial directory for diagnosis and use another destination.

```sh
umask 077
python3 pilot/prepare.py "$ARCHIVES" "$SEED"
(cd "$SEED" && sha256sum -c seed.sha256)
```

The SHA-256 of seed.sha256 must match pilot_seed_manifest_sha256. The renderer pins this value in the startup configuration. Preserve relative paths. No seed, generated manifest, credentials, database directory or rendered configuration belongs in Git.

## PostgreSQL 16 replay

Use an empty, disposable PostgreSQL 16 cluster with no network listener, no shared roles and a private Unix socket. Create an empty database named hartland and run as its isolated administrator. Role creation affects the cluster. The transaction creates nh_reader without LOGIN, restricts it to the published relations and keeps nh_input private. The loader rejects an existing reader or either target schema. Run psql without a startup file. The seed directory is the client working directory.

```sh
root=$PWD
(cd "$SEED" && psql -X -h "$SOCKET" -d hartland -f "$root/pilot/load.sql")
PGOPTIONS='-c role=nh_reader -c default_transaction_read_only=on -c work_mem=48MB -c max_parallel_workers_per_gather=0 -c enable_nestloop=off' \
  psql -X -h "$SOCKET" -d hartland -f run-set/new-hartland/sql/run.sql
```

The settings apply to the rehearsal session. Serial execution avoids dependence on a large shared-memory mount, and discouraging nested loops keeps the store cohort comparison practical. This simplified loader preserves primary keys, unique, check and non-null constraints from the direct pilot export and omits foreign keys. It neither creates absent return receipts or replacement shipments nor loads held finance, scorer, checkpoint or document payloads. Missing evidence remains unknown. See the [SQL guide](../run-set/new-hartland/README-SQL.md) for the read-only questions and limits.

## Offline deployment render

The optional renderer requires PyYAML 6. It makes no cluster calls. Supply an external JSON object with the keys metadata, translate, validate, dispatch, query and worker. Each value is an authorized repository path such as registry.example.org/team/query, without a tag, digest or credentials. The template supplies the exact image digests, including PostgreSQL for Linux amd64. The six application images require separate access. This package distributes no server executable or registry credentials.

```sh
python3 pilot/render.py nh-pilot-example "$IMAGE_REPOSITORIES" > "$PRIVATE_OUTPUT"
```

The output is for a **new, empty namespace only**. Never apply it over an existing deployment. Review storage, the default storage class and reclaim policy, node capacity, image access, administrator access and network policy enforcement before authorizing a deployment. The template requests a 40 GiB data volume and a separate 10 GiB seed volume. It starts at zero replicas with no Service, ingress, external database, Git refresh or service account token. The network policy requires ingress and egress enforcement. Pod and node administrators remain trusted.

Before startup, a separately authorized operator must place the prepared data/, feeds/ and seed.sha256 at the seed volume root, readable by UID 70, and detach the writer. Only the initializer mounts the seed, read-only. Run one replica at most. Initialization checks the seed, loads on a private socket, rotates a random read-only login into a memory volume shared only with the worker and promotes the completed data directory after shutdown. The other services use loopback. Keep the pod isolated. No external authentication or write authorization is established.

A failed import leaves its staging directory for diagnosis. A mismatched release marker stops initialization. For recovery, stop the isolated replica and retain both volumes, the seed, the original configuration and model together. Use fresh volumes for a new release. No switch of existing consumers is part of this package.
