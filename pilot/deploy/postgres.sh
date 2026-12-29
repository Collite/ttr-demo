#!/bin/sh
set -eu
umask 077
export PGDATA=/work/pilot
[ "$(cat "$PGDATA/PG_VERSION")" = 16 ]
mkdir -p /tmp/sock
chmod 0700 /tmp/sock
exec postgres -D "$PGDATA" -k /tmp/sock -c listen_addresses=127.0.0.1 \
  -c unix_socket_permissions=0700 -c max_connections=12 -c shared_buffers=256MB \
  -c max_wal_size=2GB -c jit=off -c log_min_error_statement=panic -c log_error_verbosity=terse
