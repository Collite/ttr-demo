# automation — the automation package

What an automation of Hartland builds on. The automation service reads this folder beside `../model/`, as one project.

| path | what |
|---|---|
| `automation.ttrm` | `model automation`, package `hartland.automation`: the parameters that the model's own definitions read, and the operators' role |
| `worlds/demo.ttrm` | the world `hartland.worlds.demo`: engines, storages with `writable:`, identities and executors |
| `tests/` | the package's suite (`just verify-model` runs it) |

**There is no automation here today.** The earlier ones (recipes that end with actions, the programs and deployments that
ran them, the processes and exports around them) were removed: the language they were written in is being replaced.
The first automation in the new form, the release of an order, is still to come. Until then a service that serves this
repository serves no automation, and that is a healthy state: it loads the package and reports itself up.

**Keep `automation.ttrm`, with its `model automation` header.** The service's tables need the toolchain's own automation
entities (`obligation`, `state_history`), which are loaded only beside a file that declares `model automation`. Without
one the service refuses the commit.

**The parameters** are the ones the conceptual phases of `../model/cn/phases.ttrm` read (`:tolerance`, `:return_window`,
`:abuse_share`, `:small_value`). `just cn-hygiene` reads this file with the model for that reason.

**Why the world is here, not in `../model/`.** It names the toolchain's automation entities. metadata and the lexicon
build read `../model/` alone, and would report those names unresolved (the lexicon build refuses to load such a model).
So nothing under `../model/` names an automation object; `../model/` only carries the lifecycles (`states:`).

The documents an automation reads and writes are in `../model/` (`model/er/orders.ttrm`, `returns-flow.ttrm`,
`proposals.ttrm`), their words in `model/lexicon/{en,cs}/automation.ttrm`, and the rows behind them come from
`../data/automation/`.
