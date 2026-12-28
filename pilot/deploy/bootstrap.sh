#!/bin/sh
# Only the database init container sees the seed directory and the private socket.
set -eu
umask 077
export PGHOST=/scratch/socket PGUSER=postgres PGDATABASE=postgres
unset PGHOSTADDR PGSERVICE PGPASSWORD
mkdir -p "$PGHOST"
chmod 0700 "$PGHOST"
cd /seed
release=$(cat /config/revision)
db=/work/pilot
if [ -e "$db" ]; then
  [ -f "$db/PG_VERSION" ] && [ "$(cat "$db/PG_VERSION")" = 16 ] &&
    [ "$(cat "$db/nh-release")" = "$release" ] || {
    echo 'Refusing unrecognized or different existing PostgreSQL volume' >&2
    exit 1
  }
  # A storage driver may have widened the top directory mode for fsGroup.
  chmod 0700 "$db"
  export PGDATA="$db"
  fresh=no
else
  # Exclusive staging directory. Never erase or overwrite a failed import.
  export PGDATA=/work/pilot-loading
  fresh=yes
  sha256sum -c /config/manifest.sha
  sha256sum -c seed.sha256 >/dev/null
  mkdir -m 0700 /work/pilot-loading
  initdb -D "$PGDATA" --no-locale --encoding=UTF8 --auth-local=peer --auth-host=scram-sha-256 -U postgres >/dev/null
fi
# All init work is on a private Unix socket, with TCP disabled.
pg_ctl -D "$PGDATA" -o "-k $PGHOST -c listen_addresses='' -c unix_socket_permissions=0700 -c log_statement=none -c log_min_error_statement=panic -c log_error_verbosity=terse -c jit=off" -w start
stop_db() { pg_ctl -D "$PGDATA" -m fast -w stop; }
trap stop_db EXIT
if [ "$fresh" = yes ]; then
  createdb hartland
  psql -X -q -v ON_ERROR_STOP=1 -d hartland -f /config/load.sql >/dev/null
fi
# Rotate on every pod creation. Only the worker gets the plaintext via a memory volume.
psql -X -qAt -v ON_ERROR_STOP=1 -d hartland <<'SQL'
SELECT gen_random_uuid()::text || gen_random_uuid()::text AS pw \gset
ALTER ROLE nh_reader LOGIN PASSWORD :'pw';
\o /worker-key/pg.conf
SELECT 'password = "' || :'pw' || '"';
\o
\unset pw
SQL
chmod 0440 /worker-key/pg.conf
stop_db
trap - EXIT
if [ "$fresh" = yes ]; then
  printf '%s\n' "$release" > "$PGDATA/nh-release"
  mv -T "$PGDATA" "$db"
fi
mkdir -p /model-root/model
tar -xzf /config/model.tar.gz -C /model-root
chmod -R g+rX /model-root/model
chmod g+r /model-root/modeler.toml
