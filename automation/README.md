# automation — Czech Hartland serving package

The automation service reads this folder beside `../model/` as one project.

| Path | Purpose |
|---|---|
| `automation.ttrm` | Retained automation parameters and the `hartland-ops` operator role. The `model automation` header is required for the toolchain's automation entities. |
| `worlds/demo.ttrm` | `hartland.worlds.demo`: ERP and ledger engines, staging, identities and executors. The ERP storage has no writable targets; the automation ledger retains its writable declarations. |
| `tests/` | Package and world contract tests and their local project-loading helper. |

No automation recipes, deployments or processes are declared here. ERP write procedures and rights require separate work; a retained ledger declaration does not grant ERP writes. The replacement Czech model is not assumed to contain legacy lifecycle attributes, documents or data. The world and package remain under `automation/` because the model-only reader and lexicon build do not load automation entities.
