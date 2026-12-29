# Hartland

The Czech release uses the files in [the release manifest](release.json). See [delivery instructions](DELIVERY.md) and [attribution](reference/SOURCES.md).

The generator scripts, test helpers and fixture views in this directory support the repository’s CI jobs. They are outside the Czech deployment. Use the Czech release inputs for the Hartland database. Never apply the fixture SQL or generator to the serving database.

[order-release](order-release/README.md) is the one addition to the Czech database after its load: what holds an order, and the procedure that releases it. Its operator applies it by hand.
