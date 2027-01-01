# Review records for [sec-edgar-demo #47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47)

These frozen records come from the local review on 1 January 2027.
The accepted EARS revision was `48e27fd7ebd26e20870ae4e2c6fae6f9f36d9ccb`.
The earlier executable checks ran at `4f9d82f9df26fd603ce033b1b02f812d7693db70`.
Use the owning issue for the review and the [authority guide](../requirements/README.md)
for dated decisions. Historical hashes identify earlier runs only.

* `authority.tsv`, `qualified.tsv` and `obligations.tsv` preserve independent
  comparisons from the EARS review. They map source and owner to revision,
  declaration to decision, and invocation to scope and check. Clause hashes
  cover trigger, response, counterexample and limit, joined with tabs.
* `exports.tsv` is the GHC surface. `trace.tsv` records source hashes and
  constraints at the earlier check. `declarations.tsv` assigns compiler
  records to those contexts. See [the profile](../../ci/liquid/README.md)
  for exclusions. `cases.tsv` keeps family, key and reviewed selection
  together. A repeated spelling in another family cannot stand in for it.
* `tasks.json` selects runnable source regions and recorded output excerpts.
  `events.tsv` lists the observed replay path. The independently checked
  edge list in `receipt.json` limits the diagram to that path.
* `receipt.json` records prior commands with their log digests, the plan,
  the review window and the input hashes for this projection. The inputs
  include the current package descriptors and documentation. These can
  differ from the earlier proof inputs. The archive members list starts
  from the two reviewed distributions and includes the new maintained
  files. Generated members come from the renderer. The enclosing commit,
  archive hashes and final rerun logs belong in a separate review receipt.

Use the [edit map](../../.agents/HARNESS.md) from a checkout. Demonstrate
the affected case and a healthy neighbor on the new revision. Compare
fresh GHC, component, declaration, case and archive inventories both ways
before replacing snapshots or changing pins. Preserve the prior revision
and record omissions. Verify the review window against the actual date
before relying on the evidence. Reproduction checks the explicit as-of
date so a later build can reconstruct a historical view without a clock.

The [installer tool update](https://github.com/black-belt-badger/sec-edgar-demo/pull/50)
repinned the Stack installation check to
`11232715bd78db23b829c31a31bfcd56319689dd`. The Liquid profile has its
own dependencies. Reproduce the offline origin controls and the installed
rehearsal separately before drawing conclusions about this archive.

## Original Demo 0.1.1.1

The [#47 landing](https://github.com/black-belt-badger/sec-edgar-demo/tree/a71e390981bd0247afe05848b8e10220d4639fa2/design/evidence)
preserves the prior inputs. The command log hashes, case revisions, trace
counts and `priorPlan` still refer to the earlier offline run above.
The current `plan` and `build` fields identify the new prepared profile.
The [#48 decision](https://github.com/black-belt-badger/sec-edgar-demo/issues/48#issuecomment-8283873173)
supplies the DEMO-15.r1 release pins. Its filtering rule is unchanged.
The origins example includes the additional origin controls outside
the model. Compare it with the current verifier output and run
`node scripts/check-views.mjs --plan` against the prepared profile
before recording the separate release results.
