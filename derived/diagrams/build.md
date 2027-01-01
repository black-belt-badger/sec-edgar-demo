# Selected profile dependencies

1. demo app → sec-edgar-demo · version 0.1.1.0 (`exe:sec-edgar-demo depends on sec-edgar-demo-0.1.1.0-inplace`)
2. demo app → sec-edgar-client · version 0.1.3.0 (`exe:sec-edgar-demo depends on sec-edgar-client-0.1.3.0-bcddfcfb72de31cd4e790951e50feb92ce65f3500c78271d0cd94cd9e7396ec5`)
3. sec-edgar-demo → sec-edgar-api · version 0.1.3.0 (`lib depends on sec-edgar-api-0.1.3.0-0f0aeb251af207784aa8fdafa3016debb1ce3317aba6884ac09b6691523d8c83`)

Source · profile plan SHA-256 `fef09f57343db798a9f4551763e7d693564af0b66c3266878b9640b4494a3718`. Arrows point from the consumer to a direct dependency. These are build units. They establish no runtime service boundary.

[Return to the task](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
