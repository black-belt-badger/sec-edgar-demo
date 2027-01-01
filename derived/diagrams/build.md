# Selected profile dependencies

1. demo app → sec-edgar-demo · version 0.1.1.1 (`exe:sec-edgar-demo depends on sec-edgar-demo-0.1.1.1-inplace`)
2. demo app → sec-edgar-client · version 0.1.3.1 (`exe:sec-edgar-demo depends on sec-edgar-client-0.1.3.1-1f4448abd244fb4a34bef0e04638623a9f673225a17e04658b241a4b30b4eca3`)
3. sec-edgar-demo → sec-edgar-api · version 0.1.3.1 (`lib depends on sec-edgar-api-0.1.3.1-dfd868807dfe331fed7b5287ff1fa984392a4699e0ccb549cf6f8a3f7d01bc2f`)

Source · profile plan SHA-256 `a5919871de60d30d482f9d7d703065418d3b407630714671b489524895764904`. Arrows point from the consumer to a direct dependency. These are build units. They establish no runtime service boundary.

[Return to the task](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.1` source archive.
