# What holds an order

An order in the state `held` waits for somebody to decide. These files add the records of what it waits for, the remarks its customer wrote, and one procedure that releases a block.

| Table | One row is |
|---|---|
| `hartland.order_block` | one block of an order: `payment`, `stock` or `comment`; `active`, `released` or `withdrawn`. An order has at most one of a type. |
| `hartland.order_remark` | one remark on an order. The texts are written by hand, in Czech and English, and name nobody. |
| `hartland.order_block_call` | one call of the procedure, by its key. It is the procedure's own table and is not in the [model](../../model/README.md). |

The rows are derived from the orders that are held when the files are applied. The same orders give the same rows and the same keys.

## The procedure

```sql
CALL hartland.release_order_block(<block_id>, <action_id>, NULL);
```

| `result_code` | Meaning |
|---|---|
| 0 | The block is released. With the last active block the order goes from `held` to `released` and keeps its `hold_reason`. |
| 1 | The block is not active any more. |
| 2 | There is no such block. |
| 3 | The order is not held. |
| 4 | The key was used for another block. Nothing changes. |

`action_id` is the caller's key for one release. A call that comes again with the same key and the same block gets the first answer and changes nothing. That also holds for two calls at the same moment. The procedure neither commits nor rolls back; its caller does. It works only at `READ COMMITTED`, the default; a call at any other isolation level is refused with an error and changes nothing.

## Applying the files

**Only the database's operator applies them**, in a session that may act as the role `hartland`, on a database that has the release's schema. The role `hartland_cz_writer` has to be there. There is no recipe for it on purpose.

| Order | File | A second run |
|---|---|---|
| 1 | `10-tables.sql` | is refused |
| 2 | `20-rows.sql` | is refused while there are rows |
| 3 | `25-example-order.sql` | is refused |
| 4 | `30-procedure.sql` | replaces the procedure with itself |
| 5 | `40-rights.sql` | changes nothing |
| 6 | `verify.sql` | changes nothing, ever; it fails with the reason and prints the counts |

Every file is one transaction. `20-rows.sql` makes temporary tables, so the role `hartland` needs the right `TEMPORARY` on the database while it runs. `hartland_cz_writer` may call the procedure and gets no right on any table. Nobody gets a right to read the tables here.

On the release's pilot data `verify.sql` counts, after the first run and after a reset, without the example order below:

| Blocks | Active | Withdrawn |
|---|---|---|
| `payment` | 1,922 | 0 |
| `stock` | 600 | 0 |
| `comment` | 456 | 25 |

146 orders have all three types active. There are 641 remarks, 321 in Czech and 320 in English.

`reset.sql` is the way back for a demo: every order that has a block is held again, its released blocks are active and the calls are forgotten.

## The example order

In the pilot data every customer of an order held as `overdue` still owes, and every order with a `stock` block is short. So that a demo can also show an order that may go, `25-example-order.sql` adds a made-up one: nothing of its customer is overdue and its goods are in stock. When both its blocks are released, the order goes out whole.

- **Everything of it begins with `A3-`,** which the data does not use: the order `A3-0001` and its customer `A3-0001`, who has no outstanding invoice.
- **It adds** one row to each of `customer`, `delivery_point`, `sales_order` and `sales_order_line`, and two to `order_block`. No other row is changed.
- **Any count or sum over those tables sees it.** Leave out what begins with `A3-` to get the numbers of the release. Its line has no price, and it was ordered in a week that the run-set's seasonal averages do not read.
- **`remove-example-order.sql` takes it out again.** Run it first when the blocks are to be built anew: `20-rows.sql` would give this order the wrong ones. `reset.sql` brings it back to its first state like every other order.

## Tests

`just order-release-test` runs the suite on a throwaway local PostgreSQL with a small world of its own ([fixture](tests/fixture.sql)). It needs `uv` and no Docker.
