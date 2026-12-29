# Hartland agents

`hartland.yaml` points the analytics Shem at area `hartland`. The serving model must
provide that area and its correct Czech complaint entities and relationships; the
agent definition does not create them. The two example questions concern all recorded
quality complaints on their respective dates, not only complaints linked to shipments.
They are examples, not evidence that the current model or data can answer them.

The `kantheon-area-hartland` visibility role remains unchanged. It does not enforce
row scope: `kantheon-scope-dc-5` callers must be denied replacement Hartland data at
every entry point until equivalent Czech scope exists. An agent prompt or Shem is not
an access control.

Finance has no replacement approved query set. Its Shem retains its existing visibility
role but has no suggestions or preferred queries. An empty subset is not a proven
route-denial mechanism: the deployment and router owners must keep Finance unavailable
until a separately reviewed replacement exists. The remaining bilingual prompt files
retain their runtime template contracts; Czech is the only supported demo locale.
