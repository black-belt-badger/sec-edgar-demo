# Offline replay

1. Demo summary → Fixture · Read recorded rows (`fixtures/submissions.json`)
2. Demo summary → API decoder · Check issuer and rows (`src/Demo/Filings.hs`)
3. Demo summary → Standard output · Print both rows (`app/Main.hs`)

The Demo reads a packaged fixture and formats two rows inside the local application. The API decodes the response. No remote service participates in this summary.

[Return to the task](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
