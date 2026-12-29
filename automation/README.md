# automation — Czech Hartland serving package

The automation service reads this folder beside `../model/` as one project.

What it decides today: **may one blocked order go out?** A caller asks the workflow `release_blocked_order` with the number of an order and the key of one of its blocks. The recipe for the type of the block reads the facts, its rule set picks a route, and the block is released, kept or left to a person. The caller polls for the end of the run: one of six outcomes, or `failed`.

| Route | What happens | Outcome |
|---|---|---|
| `release` | the procedure `hartland.release_order_block` is called | `resolved`; `not resolved` when it refuses; `not yet known` when its answer was lost; `dry run, nothing written` |
| `keep` | nothing | `not resolved` |
| `not_active` | nothing, the block holds the order no more | `not active` |
| `hand_over` | nothing, a person decides | `to be finished by a worker` |

A value that is missing or not clear hands over; it never releases.

**A run can also end `failed`, without an outcome or a message:** when the database or the language model does not answer, when a policy refuses the write, or when the time is over. The caller then reads the effects of the run to see whether the release was sent.

What is easy to miss:
- **Stock** is what is on hand less what is reserved, and an order's need of an item is the sum of its lines.
- **Payment:** an order that is held for the customer's credit limit goes to a person when nothing keeps it. No rule here weighs a credit limit.
- **A release reserves nothing.** Two orders that are decided at the same moment can each count on the same goods.
- **Two requests for one block at the same moment:** one releases it, the other ends `not resolved` with "the block is not active any more".

## Where to change what

A piece stands in one file, and the file has its name.

| Path | Purpose |
|---|---|
| `automation.ttrm` | The parameters, `invoice_tolerance` among them, and the operator role `hartland-ops`. The `model automation` header is required for the toolchain's automation entities. |
| `rules/` | One rule set for each type of block, and `block_state`, which all three ask first. Golden cases in `rules/tests/`. |
| `recipes/` | What each decision reads. "Today" is the last day of `stock_day`: the data has its own calendar. Golden cases from the rows to the route in `recipes/tests/<recipe>.yaml`. |
| `llm/` | The types a customer's remark can have, and the call that gives each remark one. Golden remarks in `llm/tests/`. |
| `workflows/` | `release_blocked_order`, and `format_release`, which words the outcome. Golden cases in `workflows/tests/`. |
| `operations/`, `queries/` | The read of a block and the release, with the meaning of each code of the procedure. |
| `worlds/demo.ttrm` | `hartland.worlds.demo`: engines, staging, identities, executors, the client, the grants and the deployment. The ERP storage has no writable targets: a write goes only through the procedure. |
| `<name>/<name>.bundle/` | Generated and committed: what the automation service reads. Never edited by hand. |
| `tests/` | The package suite and its project-loading helper; `recipe-cases.sh`, which runs the golden cases of the recipes on a throwaway PostgreSQL. |

**A recipe without golden cases cannot be approved in the automation service,** and no workflow that uses it can start. `just check-automation` fails when the file `recipes/tests/<recipe>.yaml` is missing. `ttrp test` does not run these cases; `just verify-automation` does, and it needs `uv`.

A new type of remark needs its item in `order_remark_types.ttrm`, its line in the prompt of `order_remark_type.ttrm`, its row in `rules/comment_block.ttrp` and a golden remark; the package suite says which one is missing. The golden remarks ask no model by themselves.

## Check and build

`toolchain.lock`'s `[ttrp]` names the toolchain. With `Collite/ttr-core` checked out at that tag and built in `../ttrp` (or anywhere, given as the argument):

```sh
just verify-automation     # the texts, the golden cases, the package suite
just build-automation      # after a change of a text, a parameter, the pin, or of a table or column in the model that a recipe reads
just check-automation      # the committed bundles are those of the texts, and every recipe has golden cases
```

The world and the package stand here and not under `model/`, because the readers of the model alone do not load automation entities.
