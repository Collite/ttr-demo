#!/usr/bin/env bash
# The suite of data/order-release, on a throwaway local Postgres (data/automation/tests/pg-local.sh: no Docker, no
# cluster) with the small world of fixture.sql. Every group of cases has its own copy of the prepared database.
#
#   tests/test-order-release.sh          `just order-release-test`
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DIR="$(cd "$HERE/.." && pwd)"
# shellcheck source=../../automation/tests/pg-local.sh
source "$DIR/../automation/tests/pg-local.sh"
pg_local_start || exit 1
WORK="$(mktemp -d "${TMPDIR:-/tmp}/order-release.XXXXXX")"
trap 'exec 3>&- 2>/dev/null; pg_local_stop; rm -rf "$WORK"' EXIT
trap '' PIPE   # a first session that has died is a failed case, not the end of the suite
# shellcheck source=../../extend/tests/lib-test.sh
source "$DIR/../extend/tests/lib-test.sh"

apply() { # apply <db> <file> [psql args...] → psql's exit code; what it said is in $WORK/said
  local db="$1" file="$2"; shift 2
  pg "$db" -q "$@" -f - < "$DIR/$file" > "$WORK/said" 2>&1
}
applies() { # applies <label> <db> <file> [psql args...]
  local label="$1"; shift
  if apply "$@"; then ok "$label"; else bad "$label: $(tail -3 "$WORK/said")"; fi
}
refused() { # refused <label> <words of the refusal> <db> <file> [psql args...]
  local label="$1" words="$2"; shift 2
  if apply "$@"; then bad "$label: it was not refused"
  elif grep -qF "$words" "$WORK/said"; then ok "$label"
  else bad "$label: refused with $(tail -3 "$WORK/said")"; fi
}
copy() { pgq postgres "CREATE DATABASE $2 TEMPLATE $1" >/dev/null; }
state() { # state <db> — one fingerprint of the blocks, the remarks, the calls and the orders
  pgq "$1" "SELECT md5(string_agg(x, '|' ORDER BY x)) FROM (
              SELECT 'b' || b::text AS x FROM hartland.order_block b UNION ALL
              SELECT 'r' || r::text FROM hartland.order_remark r UNION ALL
              SELECT 'c' || c::text FROM hartland.order_block_call c UNION ALL
              SELECT 'o' || o::text FROM hartland.sales_order o) s"
}
call() { # call <db> <block> <key> — the outcome's code, as the role that may only call
  PGUSER=hartland_cz_writer pgq "$1" "CALL hartland.release_order_block($2, '$3', NULL)" 2>&1
}
block() { # block <db> <order_no> <type> → its block_id
  pgq "$1" "SELECT block_id FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id)
            WHERE order_no = '$2' AND block_type = '$3'"
}
order() { pgq "$1" "SELECT status || ' ' || hold_reason FROM hartland.sales_order WHERE order_no = '$2'"; }
blocks() { # blocks <db> <order_no> → comment=active payment=released …
  pgq "$1" "SELECT string_agg(block_type || '=' || state, ' ' ORDER BY block_type)
            FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE order_no = '$2'"
}
calls() { pgq "$1" "SELECT count(*) FROM hartland.order_block_call"; }
changes() { pgq "$1" "SELECT count(*) FROM public.status_change"; }
until_true() { # until_true <db> <sql> — up to 10 seconds
  local i
  for i in $(seq 1 100); do [ "$(pgq "$1" "$2")" = t ] && return 0; sleep 0.1; done
  return 1
}
hold_open() { # hold_open <db> <sql> — a session that ran <sql> in a transaction it has not ended; ended by let_go
  rm -f "$WORK/in"; mkfifo "$WORK/in"
  PGAPPNAME=first PGUSER=hartland_cz_writer pg "$1" -tAq < "$WORK/in" > "$WORK/first" 2>&1 &
  FIRST=$!
  exec 3> "$WORK/in"
  echo "BEGIN; $2" >&3
  until_true "$1" "SELECT count(*) = 1 FROM pg_stat_activity WHERE application_name = 'first' AND state = 'idle in transaction'"
}
let_go() { echo "$1;" >&3; exec 3>&-; wait "$FIRST"; }
second_waits() { # second_waits <db> <block> <key> — starts the second call and sees that it waits for a lock
  PGAPPNAME=second call "$1" "$2" "$3" > "$WORK/second" &
  SECOND=$!
  until_true "$1" "SELECT count(*) = 1 FROM pg_stat_activity WHERE application_name = 'second' AND wait_event_type = 'Lock'"
}

createdb base || exit 1
pg base -q -f - < "$HERE/fixture.sql" || exit 1

echo "== the files, in their order, and each a second time"
applies "10-tables.sql" base 10-tables.sql
applies "20-rows.sql" base 20-rows.sql
copy base plain
applies "25-example-order.sql" base 25-example-order.sql
applies "30-procedure.sql" base 30-procedure.sql
applies "40-rights.sql" base 40-rights.sql
applies "verify.sql" base verify.sql -v min_all_three=1
FIRST_STATE="$(state base)"
refused "10-tables.sql again is refused" 'already exists' base 10-tables.sql
refused "20-rows.sql again is refused" 'there are rows already' base 20-rows.sql
refused "25-example-order.sql again is refused" 'is taken, or the order is there already' base 25-example-order.sql
applies "30-procedure.sql again" base 30-procedure.sql
applies "40-rights.sql again" base 40-rights.sql
applies "verify.sql again" base verify.sql -v min_all_three=1
expect "nothing changed" "$(state base)" = "$FIRST_STATE"
refused "verify.sql asks for twenty orders with all three when nothing else is said" 'all three types active' base verify.sql

echo "== the rows"
expect "a payment block for every held order and for no other" \
  "$(pgq base "SELECT count(*) || ' ' || count(*) FILTER (WHERE status = 'held') FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE block_type = 'payment' AND order_no LIKE 'T-%'")" = "40 40"
expect "a stock block for the orders above the last day's stock, not for those equal to it or without a row" \
  "$(pgq base "SELECT string_agg(right(order_no, 2), ' ' ORDER BY order_no) FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE block_type = 'stock' AND order_no LIKE 'T-%'")" = "28 29 32 33 36 37 40"
expect "no block for an order that is not held" \
  "$(pgq base "SELECT count(*) FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE order_no IN ('T-0000', 'T-0041', 'T-0042')")" -eq 0
expect "remarks exactly for the orders with a comment block" \
  "$(pgq base "SELECT count(*) FROM (SELECT sales_order_id FROM hartland.order_block WHERE block_type = 'comment') b FULL JOIN (SELECT DISTINCT sales_order_id FROM hartland.order_remark) r USING (sales_order_id) WHERE b.sales_order_id IS NULL OR r.sales_order_id IS NULL")" -eq 0
expect "one or two remarks an order, both cases" \
  "$(pgq base "SELECT string_agg(DISTINCT n::text, ' ') FROM (SELECT count(*) n FROM hartland.order_remark GROUP BY sales_order_id) x")" = "1 2"
expect "blocks that are withdrawn" "$(pgq base "SELECT count(*) FROM hartland.order_block WHERE state = 'withdrawn'")" -ge 1
expect "the keys run from 1 without a gap" \
  "$(pgq base "SELECT (SELECT min(block_id) = 1 AND max(block_id) = count(*) FROM hartland.order_block) AND (SELECT min(remark_id) = 1 AND max(remark_id) = count(*) FROM hartland.order_remark)")" = t
createdb twin
sed '/^CREATE ROLE/d' "$HERE/fixture.sql" | pg twin -q -f - && apply twin 10-tables.sql && apply twin 20-rows.sql && apply twin 25-example-order.sql
expect "a second build from the same world has the same rows" "$(state twin)" = "$FIRST_STATE"

echo "== the example order"
others() { # others <db> — one fingerprint of everything but the example order
  pgq "$1" "SELECT md5(string_agg(x, '|' ORDER BY x)) FROM (
              SELECT 'b' || b::text AS x FROM hartland.order_block b JOIN hartland.sales_order o USING (sales_order_id) WHERE order_no NOT LIKE 'A3-%' UNION ALL
              SELECT 'r' || r::text FROM hartland.order_remark r UNION ALL
              SELECT 'l' || l::text FROM hartland.sales_order_line l JOIN hartland.sales_order o USING (sales_order_id) WHERE order_no NOT LIKE 'A3-%' UNION ALL
              SELECT 'o' || o::text FROM hartland.sales_order o WHERE order_no NOT LIKE 'A3-%' UNION ALL
              SELECT 'k' || c::text FROM hartland.customer c WHERE code NOT LIKE 'A3-%' UNION ALL
              SELECT 'd' || d::text FROM hartland.delivery_point d WHERE name NOT LIKE 'A3-%' UNION ALL
              SELECT 's' || s::text FROM hartland.stock_day s) s"
}
season() { PGOPTIONS='-c search_path=hartland' pg "$1" -tAq -f - < "$DIR/../../run-set/hartland/sql/season.sql"; }
expect "its two blocks, active, behind all the others" \
  "$(blocks base A3-0001) $(pgq base "SELECT min(block_id) = (SELECT count(*) - 1 FROM hartland.order_block) FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE order_no = 'A3-0001'")" = "payment=active stock=active t"
expect "it asks for the item with the most free stock, in that centre" \
  "$(pgq base "SELECT sku_id || ' ' || dc_site_id || ' ' || qty_cases FROM hartland.sales_order_line JOIN hartland.sales_order USING (sales_order_id) WHERE order_no = 'A3-0001'")" = "2 1 2.000"
expect "nothing else is changed" "$(others base)" = "$(others plain)"
expect "the seasonal averages do not see it" "$(season base)" = "$(season plain)"
expect "… and there is something to see" "$(season plain | wc -l | tr -d ' ')" = 1
copy base winter
pg winter -q -c "UPDATE hartland.sales_order SET ordered_on = DATE '2025-12-15' WHERE order_no = 'A3-0001'"
if [ "$(season winter)" = "$(season plain)" ]; then bad "… the control: ordered in December it is seen"; else ok "… the control: ordered in December it is seen"; fi
taken() { # taken <what> <sql> — a world with one key of it taken: the file is refused and leaves nothing
  # Without the foreign keys, which the release's own tables do not have: with them nothing could stand there alone.
  createdb "taken" -T plain && pg taken -tAq -c "SELECT format('ALTER TABLE %s DROP CONSTRAINT %I;', conrelid::regclass, conname) FROM pg_constraint WHERE contype = 'f' AND connamespace = 'hartland'::regnamespace" | pg taken -q -f - \
    && pg taken -q -c "$2" || bad "$1: the world was not built"
  local before; before="$(state taken) $(pgq taken "SELECT count(*) FROM hartland.customer") $(pgq taken "SELECT count(*) FROM hartland.delivery_point")"
  refused "refused when $1 is taken" 'is taken, or the order is there already' taken 25-example-order.sql
  expect "… and nothing is added" "$(state taken) $(pgq taken "SELECT count(*) FROM hartland.customer") $(pgq taken "SELECT count(*) FROM hartland.delivery_point")" = "$before"
  pgq postgres "DROP DATABASE taken" >/dev/null
}
taken "the customer's id" "INSERT INTO hartland.customer VALUES (-4873708564884715571, 'T-2', 'Test', 'small_retail', 14, 'small_retail', 'active')"
taken "the prefix in a customer's code" "UPDATE hartland.customer SET code = 'A3-7'"
taken "the delivery point's id" "INSERT INTO hartland.delivery_point VALUES (6883107438496109450, 1, 'Test', 'Town 1', 11, 1, 15)"
taken "the order's id" "INSERT INTO hartland.sales_order (sales_order_id, order_no, ordered_on, status, dc_site_id) VALUES (5844298841631906993, 'T-0099', DATE '2025-12-01', 'open', 1)"
taken "the prefix in an order's number" "UPDATE hartland.sales_order SET order_no = 'A3-7' WHERE order_no = 'T-0000'"
taken "the line's id" "UPDATE hartland.sales_order_line SET sales_order_line_id = 1550279644620629129 WHERE sales_order_line_id = 11"
taken "the prefix in a delivery point's name" "UPDATE hartland.delivery_point SET name = 'A3-7'"
taken "the customer of a delivery point" "UPDATE hartland.delivery_point SET customer_id = -4873708564884715571"
taken "the customer of an order" "UPDATE hartland.sales_order SET customer_id = -4873708564884715571 WHERE order_no = 'T-0000'"
taken "the order and the number of a line" "UPDATE hartland.sales_order_line SET sales_order_id = 5844298841631906993, line_no = 1 WHERE sales_order_line_id = 11"
taken "the order of a block" "UPDATE hartland.order_block SET sales_order_id = 5844298841631906993 WHERE block_id = 1"
taken "the customer of an invoice" "INSERT INTO hartland.invoice VALUES (1, -4873708564884715571)"
createdb empty; sed '/^CREATE ROLE/d' "$HERE/fixture.sql" | pg empty -q -f - && apply empty 10-tables.sql
refused "refused before 20-rows.sql" 'run 20-rows.sql first' empty 25-example-order.sql
copy plain scarce
pg scarce -q -c "UPDATE hartland.stock_day SET reserved_cases = greatest(on_hand_cases - 1, 0)"
refused "refused when nothing is free: what is reserved is not" 'has 2 free cases' scarce 25-example-order.sql
copy base whole
expect "the first of its blocks" "$(call whole "$(block whole A3-0001 payment)" e-1) $(order whole A3-0001)" = "0 held overdue"
refused "verify.sql sees a block of it that is not active" 'are not both active' whole verify.sql -v min_all_three=1
expect "the second: the order is released" "$(call whole "$(block whole A3-0001 stock)" e-2) $(order whole A3-0001)" = "0 released overdue"
copy whole gone
applies "reset.sql" whole reset.sql
expect "… brings it back" "$(state whole)" = "$FIRST_STATE"
applies "remove-example-order.sql after a release" gone remove-example-order.sql
expect "nothing of it is left, and nothing else is gone" "$(others gone) $(pgq gone "SELECT (SELECT count(*) FROM hartland.sales_order) || ' ' || (SELECT count(*) FROM hartland.customer) || ' ' || (SELECT count(*) FROM hartland.delivery_point) || ' ' || (SELECT count(*) FROM hartland.order_block_call)") $(state gone)" = "$(others plain) 43 1 1 0 $(state plain)"
applies "… a second time" gone remove-example-order.sql
copy plain early
pg early -q -f - < "$DIR/30-procedure.sql" && pg early -q -f - < "$DIR/40-rights.sql"
next="$(pgq early "SELECT max(block_id) + 1 FROM hartland.order_block")"
expect "a call for a number that has no block yet" "$(call early "$next" early-1)" = 2
apply early 25-example-order.sql; expect "… which the example order then gets" "$(block early A3-0001 payment)" = "$next"
expect "… and a release of it" "$(call early "$next" early-2)" = 0
applies "… the way out" early remove-example-order.sql
expect "… leaves the call that is not of the order, and only that" "$(pgq early "SELECT string_agg(action_id || ' ' || result_code, ', ') FROM hartland.order_block_call")" = "early-1 2"
refused "verify.sql sees that it is missing" '0 orders with the prefix' gone verify.sql -v min_all_three=1
applies "25-example-order.sql after the way out" gone 25-example-order.sql
expect "the same rows again" "$(state gone)" = "$FIRST_STATE"
wrong() { # wrong <what> <words> <sql> — verify.sql sees it
  pgq postgres "DROP DATABASE IF EXISTS wrong" >/dev/null; copy base wrong; pg wrong -q -c "$3" || bad "$1: the fault itself failed"
  refused "verify.sql sees $1" "$2" wrong verify.sql -v min_all_three=1
}
wrong "a second order with the prefix" '2 orders with the prefix' "UPDATE hartland.sales_order SET order_no = 'A3-7' WHERE order_no = 'T-0000'"
wrong "an invoice of its customer" 'has an invoice' "INSERT INTO hartland.invoice VALUES (1, -4873708564884715571)"
wrong "goods that are reserved" 'are not all in stock' "UPDATE hartland.stock_day SET reserved_cases = 24 WHERE sku_id = 2 AND on_hand_cases = 25"
wrong "two lines that are too much together" 'are not all in stock' "INSERT INTO hartland.sales_order_line SELECT 9001, sales_order_id, 2, 2, 24 FROM hartland.sales_order WHERE order_no = 'A3-0001'"

echo "== the codes"
copy base codes
expect "no such block: 2" "$(call codes 999999 k-none)" = 2
W="$(pgq codes "SELECT min(block_id) FROM hartland.order_block WHERE state = 'withdrawn'")"
expect "a withdrawn block: 1" "$(call codes "$W" k-withdrawn)" = 1
P2="$(block codes T-0002 payment)"
expect "an active block: 0" "$(call codes "$P2" k-2)" = 0
expect "the same block with another key: 1" "$(call codes "$P2" k-2b)" = 1
pg codes -q -c "UPDATE hartland.sales_order SET status = 'cancelled' WHERE order_no = 'T-0004'"
expect "an order that is not held: 3" "$(call codes "$(block codes T-0004 payment)" k-4)" = 3
expect "… and its block and its status stay" "$(blocks codes T-0004) $(order codes T-0004)" = "payment=active cancelled credit_limit"
expect "every call is recorded with its code" "$(pgq codes "SELECT string_agg(action_id || '=' || result_code, ' ' ORDER BY action_id) FROM hartland.order_block_call")" = "k-2=0 k-2b=1 k-4=3 k-none=2 k-withdrawn=1"
case "$(call codes "$(block codes T-0006 payment)" '')" in *'action_id is missing'*) ok "an empty key is an error" ;; *) bad "an empty key is not refused" ;; esac
case "$(PGUSER=hartland_cz_writer pgq codes "CALL hartland.release_order_block(NULL, 'k-null', NULL)" 2>&1)" in *'block_id is missing'*) ok "a missing block is an error" ;; *) bad "a missing block is not refused" ;; esac
expect "neither leaves a record" "$(calls codes)" -eq 5

echo "== the last block releases the order"
T="$(pgq base "SELECT order_no FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) WHERE state = 'active' GROUP BY order_no HAVING count(*) = 3 ORDER BY order_no LIMIT 1")"
HELD_FOR="$(order base "$T")"
copy base last
expect "the first of three" "$(call last "$(block last "$T" comment)" l-1) $(order last "$T")" = "0 $HELD_FOR"
expect "the second of three" "$(call last "$(block last "$T" stock)" l-2) $(order last "$T")" = "0 $HELD_FOR"
expect "no status has changed so far" "$(changes last)" -eq 0
expect "the last one: released, and the reason stays" "$(call last "$(block last "$T" payment)" l-3) $(order last "$T")" = "0 released ${HELD_FOR#held }"
expect "one change of a status" "$(changes last)" -eq 1
expect "released blocks have their time, the others none" "$(pgq last "SELECT count(*) FILTER (WHERE (state = 'released') <> (released_at IS NOT NULL)) || ' ' || count(released_at) FROM hartland.order_block")" = "0 3"
WO="$(pgq base "SELECT order_no FROM hartland.order_block JOIN hartland.sales_order USING (sales_order_id) GROUP BY order_no HAVING count(*) = 2 AND bool_or(state = 'withdrawn') ORDER BY order_no LIMIT 1")"
expect "a withdrawn block does not hold the order" "$(call last "$(block last "$WO" payment)" l-4) $(order last "$WO" | cut -d' ' -f1) $(blocks last "$WO")" = "0 released comment=withdrawn payment=released"

echo "== the same key again"
copy base again
A="$(block again T-0002 payment)"; B="$(block again T-0003 payment)"
expect "the first outcome, twice" "$(call again "$A" a-1) $(call again "$A" a-1)" = "0 0"
expect "one record, one change" "$(calls again) $(changes again)" = "1 1"
expect "the same key with another block: 4, and that block stays" "$(call again "$B" a-1) $(blocks again T-0003)" = "4 payment=active"
expect "… also when there is no such block" "$(call again 999999 a-1)" = 4
expect "the first record is kept, and it still answers" "$(pgq again "SELECT string_agg(action_id || ' ' || block_id || ' ' || result_code, ',') FROM hartland.order_block_call") $(call again "$A" a-1)" = "a-1 $A 0 0"
expect "a refusal is an outcome too" "$(call again 999999 a-2) $(call again 999999 a-2) $(calls again)" = "2 2 2"

echo "== the same key twice at the same moment"
copy base twice
A="$(block twice T-0002 payment)"
if hold_open twice "CALL hartland.release_order_block($A, 't-1', NULL);"; then ok "the first call is not committed yet"; else bad "the first call did not run: $(cat "$WORK/first")"; fi
if second_waits twice "$A" t-1; then ok "the second waits"; else bad "the second does not wait"; fi
let_go COMMIT; wait "$SECOND"
expect "both have the same outcome" "$(cat "$WORK/first") $(cat "$WORK/second")" = "0 0"
expect "one record, one change" "$(calls twice) $(changes twice)" = "1 1"
A="$(block twice T-0003 payment)"
hold_open twice "CALL hartland.release_order_block($A, 't-2', NULL);"; second_waits twice "$A" t-2 || bad "the second does not wait"
let_go ROLLBACK; wait "$SECOND"
expect "when the first is rolled back, the second does the work" "$(cat "$WORK/second") $(blocks twice T-0003) $(order twice T-0003)" = "0 payment=released released overdue"

A="$(block twice T-0004 payment)"; B="$(block twice T-0006 payment)"
hold_open twice "CALL hartland.release_order_block($A, 't-3', NULL);"; second_waits twice "$B" t-3 || bad "the second does not wait"
let_go COMMIT; wait "$SECOND"
expect "the same key with another block at the same moment: 4" "$(cat "$WORK/first") $(cat "$WORK/second") $(blocks twice T-0006)" = "0 4 payment=active"

echo "== two keys on one block at the same moment"
copy base one
A="$(block one T-0002 payment)"
hold_open one "CALL hartland.release_order_block($A, 'o-1', NULL);" || bad "the first call did not run: $(cat "$WORK/first")"
if second_waits one "$A" o-2; then ok "the second waits"; else bad "the second does not wait"; fi
let_go COMMIT; wait "$SECOND"
expect "one releases it, the other finds it released" "$(cat "$WORK/first") $(cat "$WORK/second") $(changes one)" = "0 1 1"

echo "== two keys on the two last blocks of an order at the same moment"
copy base two
call two "$(block two "$T" comment)" w-0 >/dev/null
S="$(block two "$T" stock)"; P="$(block two "$T" payment)"
hold_open two "CALL hartland.release_order_block($S, 'w-1', NULL);" || bad "the first call did not run: $(cat "$WORK/first")"
if second_waits two "$P" w-2; then ok "the second waits"; else bad "the second does not wait"; fi
let_go COMMIT; wait "$SECOND"
expect "both are released" "$(cat "$WORK/first") $(cat "$WORK/second") $(blocks two "$T")" = "0 0 comment=released payment=released stock=released"
expect "the order is released, once" "$(order two "$T" | cut -d' ' -f1) $(changes two)" = "released 1"
copy base race
for i in 28 29 32 33 36 37 40; do
  call race "$(block race "T-00$i" stock)" "r-$i-s" > "$WORK/race-$i-s" &
  call race "$(block race "T-00$i" payment)" "r-$i-p" > "$WORK/race-$i-p" &
done
for j in $(jobs -p); do [ "$j" = "$FIRST" ] || wait "$j"; done
expect "seven such pairs at full speed: fourteen times 0" "$(cat "$WORK"/race-* | sort | uniq -c | xargs)" = "14 0"
expect "… and every order without an active block is released once" \
  "$(pgq race "SELECT count(*) = 4 AND count(*) = (SELECT count(*) FROM public.status_change) AND bool_and(status = 'released') FROM hartland.sales_order o WHERE order_no BETWEEN 'T-0001' AND 'T-0040' AND NOT EXISTS (SELECT FROM hartland.order_block b WHERE b.sales_order_id = o.sales_order_id AND b.state = 'active')")" = t

echo "== inside a transaction that is rolled back"
copy base back
expect "the call answers 0" "$(PGUSER=hartland_cz_writer pgq back "BEGIN; CALL hartland.release_order_block($(block back T-0002 payment), 'b-1', NULL); ROLLBACK")" = 0
expect "nothing stays" "$(state back)" = "$FIRST_STATE"

echo "== only at READ COMMITTED"
copy base level
A="$(block level T-0002 payment)"
for l in "READ UNCOMMITTED" "REPEATABLE READ" "SERIALIZABLE"; do
  case "$(PGUSER=hartland_cz_writer pgq level "BEGIN ISOLATION LEVEL $l; CALL hartland.release_order_block($A, 'i-1', NULL); COMMIT" 2>&1)" in
    *'only at READ COMMITTED'*) ok "refused at $l" ;; *) bad "not refused at $l" ;; esac
done
expect "a refusal changes nothing and records nothing" "$(state level)" = "$FIRST_STATE"
expect "a default of the role is refused too" "$(pg level -q -c "ALTER ROLE hartland_cz_writer SET default_transaction_isolation = 'repeatable read'"; call level "$A" i-1 | grep -c 'only at READ COMMITTED'; pg level -q -c "ALTER ROLE hartland_cz_writer RESET default_transaction_isolation")" = 1
expect "the same key works at READ COMMITTED" "$(call level "$A" i-1)" = 0

echo "== the rights"
copy base rights
for t in order_block order_remark order_block_call sales_order; do
  for q in "SELECT count(*) FROM hartland.$t" "DELETE FROM hartland.$t" "UPDATE hartland.$t SET sales_order_id = 1" "INSERT INTO hartland.$t DEFAULT VALUES"; do
    [ "$t" = order_block_call ] && q="${q/sales_order_id = 1/block_id = 1}"
    case "$(PGUSER=hartland_cz_writer pgq rights "$q" 2>&1)" in *"permission denied for table $t"*) ok "refused: ${q%% *} on $t" ;; *) bad "not refused: $q" ;; esac
  done
done
pg rights -q -c "CREATE ROLE somebody LOGIN; GRANT USAGE ON SCHEMA hartland TO somebody"
case "$(PGUSER=somebody pgq rights "CALL hartland.release_order_block(1, 's-1', NULL)" 2>&1)" in *'permission denied for procedure'*) ok "nobody else may call it" ;; *) bad "somebody else may call it" ;; esac
expect "a caller's search_path and temporary tables change nothing" \
  "$(PGUSER=hartland_cz_writer pgq rights "CREATE TEMP TABLE order_block (block_id integer, state text); CREATE TEMP TABLE sales_order (x int); SET search_path = pg_temp; CALL hartland.release_order_block($(block rights T-0002 payment), 's-2', NULL)" 2>&1) $(blocks rights T-0002)" = "0 payment=released"
pg rights -q -c "GRANT SELECT ON hartland.order_block TO hartland_cz_writer"
refused "verify.sql sees a right on a table" 'has a right on a table' rights verify.sql -v min_all_three=1
pg rights -q -c "REVOKE SELECT ON hartland.order_block FROM hartland_cz_writer; GRANT EXECUTE ON PROCEDURE hartland.release_order_block(integer, text) TO PUBLIC"
refused "verify.sql sees a procedure that everybody may call" 'may call the procedure' rights verify.sql -v min_all_three=1

pg rights -q -c "REVOKE EXECUTE ON PROCEDURE hartland.release_order_block(integer, text) FROM PUBLIC; ALTER PROCEDURE hartland.release_order_block(integer, text) RESET ALL"
refused "verify.sql sees a procedure without a search_path of its own" 'another search_path' rights verify.sql -v min_all_three=1
apply rights 30-procedure.sql
fault() { # fault <what> <words of the refusal> <sql that breaks it> <sql that repairs it> — in the database `rights`
  pg rights -q -c "$3" || bad "$1: the fault itself failed"
  refused "verify.sql sees $1" "$2" rights verify.sql -v min_all_three=1
  pg rights -q -c "$4" || bad "$1: the repair failed"
}
ONE='PROCEDURE hartland.release_order_block(integer, text)'
fault "a writer that may become the owner" 'is a member of another role' \
  "GRANT hartland TO hartland_cz_writer WITH INHERIT FALSE, SET TRUE" "REVOKE hartland FROM hartland_cz_writer"
fault "a writer that may create in the schema" 'may create in the schema' \
  "GRANT CREATE ON SCHEMA hartland TO hartland_cz_writer" "REVOKE CREATE ON SCHEMA hartland FROM hartland_cz_writer"
fault "a second procedure of the same name" 'may call something else' \
  "CREATE PROCEDURE hartland.release_order_block(integer) LANGUAGE sql AS 'SELECT 1'" "DROP PROCEDURE hartland.release_order_block(integer)"
fault "a function that everybody may call" 'may call something else' \
  "CREATE FUNCTION hartland.other() RETURNS integer LANGUAGE sql AS 'SELECT 1'" "DROP FUNCTION hartland.other()"
fault "a writer that may pass its right on" 'may pass its right on' \
  "GRANT EXECUTE ON $ONE TO hartland_cz_writer WITH GRANT OPTION" "REVOKE GRANT OPTION FOR EXECUTE ON $ONE FROM hartland_cz_writer"
fault "a writer that may pass the schema on" 'may pass its right on' \
  "GRANT USAGE ON SCHEMA hartland TO hartland_cz_writer WITH GRANT OPTION" "REVOKE GRANT OPTION FOR USAGE ON SCHEMA hartland FROM hartland_cz_writer"
fault "calls without their key" 'have lost their key' \
  "ALTER TABLE hartland.order_block_call DROP CONSTRAINT order_block_call_pkey" "ALTER TABLE hartland.order_block_call ADD CONSTRAINT order_block_call_pkey PRIMARY KEY (action_id)"
applies "verify.sql when all of it is repaired" rights verify.sql -v min_all_three=1

echo "== the way back"
applies "reset.sql after calls" last reset.sql
expect "the first state, to the row" "$(state last)" = "$FIRST_STATE"
applies "reset.sql a second time" last reset.sql
expect "the same" "$(state last)" = "$FIRST_STATE"
applies "verify.sql after the reset" last verify.sql -v min_all_three=1
expect "a key used before the reset works again" "$(call last "$(block last "$T" comment)" l-1)" = 0
applies "verify.sql after a call" last verify.sql -v min_all_three=0

finish
