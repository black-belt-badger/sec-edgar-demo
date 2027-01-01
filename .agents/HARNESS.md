# Browser contributor guide

## Edit and check the offline guide

Use the [requirements table](../design/requirements/requirements.tsv) for
wording and owners. Read `design/requirements/README.md` in the checkout
for authority and applicability. Only the maintainer can change scope.
The Haskell definitions own behavior. Edit package membership in
`package.yaml` and regenerate the root Cabal file with Hpack 0.39.6.
Keep existing lessons, tests and models at their own paths.

The checkout has one generator and a separate fault test. Use Linux x86-64
with Node 24.22.3 as pinned in `design/evidence/receipt.json`. It uses
only built-in modules. No package install, browser or diagram service is needed.
The renderer emits PlantUML, SVG and text from the same reviewed events.
It uses fixed coordinates and emits text without measuring local fonts.

```sh
export LC_ALL=C.UTF-8 TZ=UTC
node scripts/derive.mjs --offline --check
node scripts/check-views.mjs
```

For an intentional change, edit the scenario in `design/evidence/tasks.json`
or its cited source. Keep literal output from a reviewed replay. Rerun
affected checks before refreshing input SHA-256 values and the review date.
See `design/evidence/README.md` for the receipt rules. Run
`node scripts/derive.mjs --offline --write`, inspect the complete diff and
commit the reviewed outputs. Remove obsolete files explicitly after review.
Check the committed tree again. To compare a second empty directory, add
its path after `--write`. To inspect each fresh source extraction before
building, run `node scripts/derive.mjs --offline --archive ROOT`. Add the
directory containing the rendered module pages as the last argument to
check Haddock anchors. Keep the two archive reviews and hosted review separate.

Keep the [past](../design/past.md) append-only. Update the
[present](../design/present.md) deliberately and leave the
[future](../design/future.md) to the maintainer. A changed input, new
decision or elapsed review date retires affected evidence. Stop the
disputed claim and report the input, counterexample and impact to the
issue owner. Never fix a discrepancy by editing generated prose.

Follow the [working agreement](workflow-v1.md) and the [approval rules](../AGENTS.md#human-decisions-and-agent-reviews).
