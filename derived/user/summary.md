# Print the recorded filings

Will an old file reference add more rows to the summary?

[DEMO-06.r1](../developer/DEMO-06.r1.md) · [DEMO-04.r1](../developer/DEMO-04.r1.md) · [DEMO-05.r1](../developer/DEMO-05.r1.md) · [DEMO-07.r1](../developer/DEMO-07.r1.md) · [DEMO-08.r1](../developer/DEMO-08.r1.md) · [DEMO-18.r1](../developer/DEMO-18.r1.md)

## What to expect

No. The recorded Starbucks excerpt gives two recent rows, newest first in this sample. `loadSample` reads the packaged fixture. `decodeSample` checks CIK 829224 and interprets the recent rows through the pinned API. There is no request for history or primary documents. The filing dates differ from the capture date of 6 December 2026 UTC.

With the installed application, run `sec-edgar-demo --summary` in an empty directory with no data override. The command below builds and runs from the archive. Compare stdout only. Neither needs a terminal or a User-Agent.

## Reproduce from the archive root

Read offline with no tools. To run the example, use the provided source tree with GHC 9.10.3, Stack 3.11.1 and the locked LTS 24.67 dependencies already prepared. The first dependency build may need network access. The replay uses local inputs.

```sh
stack --system-ghc --no-install-ghc --lock-file error-on-write run sec-edgar-demo -- --summary
```

From `src/Demo/Filings.hs` in this archive

```haskell
filingSummary :: Filing -> Text
filingSummary f = T.unwords [form f, T.pack (show (filedOn f)), accession f]
```

### Recorded result

```text
10-K 2025-11-14 0000829224-25-000114
10-K 2024-11-20 0000829224-24-000057
```

## What could change the result?

Empty recent rows produce no lines and success. Missing or corrupt data produces a diagnostic on stderr and a nonzero exit with no rows. A failed write is also an error. Test fixture SHA-256 · `f589e86103ddca761d0dec406f40eb94744719b45a3d12d59472f8febbb7b74f`.

Archive inputs include `fixtures/submissions.json`, `app/Main.hs`.

[All tasks](index.md) · [Owner index](../developer/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
