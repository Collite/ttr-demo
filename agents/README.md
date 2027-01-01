# Hartland agents

`hartland.yaml` points the analytics Shem at area `hartland`. The serving model must
provide that area and its correct Czech complaint entities and relationships; the
agent definition does not create them. The two example questions concern all recorded
quality complaints on their respective dates, not only complaints linked to shipments.
They are examples, not evidence that the current model or data can answer them.

The offline [pilot case fixture](../scripts/fixtures/hartland-pilot-cases.cs.json)
records exact answers from the approved synthetic SQL scenes, including the two
Czech Shem examples. `just hartland-run-set-test` checks the frozen rows and SQL
digests. `just verify-model` checks the agent definition, mounted prompt files and
the example texts. `just verify-prompts` checks the intent placeholders. The
[historical H–L drafts](../design/drafts/h-l/README.md) require their own SQL
witnesses, policies and FAST results.

The `kantheon-area-hartland` role controls whether the agent is visible.
The serving system must check each caller’s read permissions for the selected
environment before returning records or totals. If it cannot verify the
caller’s scope, it must deny the request. Prompts and example questions
cannot grant access.

Finance has no replacement approved query set. Its Shem retains its existing visibility
role but has no suggestions or preferred queries. An empty subset is not a proven
route-denial mechanism: the deployment and router owners must keep Finance unavailable
until a separately reviewed replacement exists. The remaining bilingual prompt files
retain their runtime template contracts; Czech is the only supported demo locale.
