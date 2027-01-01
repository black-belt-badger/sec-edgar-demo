# Contributor and agent workflow

Read the [edit map](.agents/HARNESS.md) and keep the maintained
[past](design/past.md), [present](design/present.md) and [future](design/future.md)
outside the generated tree. Follow the [requirements](design/requirements/requirements.tsv)
and the [evidence index](derived/developer/index.md).

Start with the [working agreement](.agents/workflow-v1.md), the owning issue and the [user guide](README.md). Use the [contributor commands](CONTRIBUTING.md) and [reviewer brief](.agents/agents/haskell-reviewer.md) for the shipped browser. [Issue #1](https://github.com/black-belt-badger/sec-edgar-demo/issues/1) covers the proposed filing finder and archive.

Before editing, record the caller, expected behavior, counterexample, scope and stopping point. Verify the numbered branch in GitHub Development. Inspect the diff, run [everyday checks](CONTRIBUTING.md#everyday-checks) and review [the installed executable](CONTRIBUTING.md#installed-archive-rehearsal) on the proposed commit. Keep dated evidence, CI attempts and gaps on the PR.

Keep Brick rendering and keyboard events in app/. Put reusable behavior under src/ and discovered Hspec modules under test/. Use public imports from the pinned EDGAR libraries. Keep live SEC traffic explicit and outside automated tests. Exercise changed navigation through the terminal smoke test. Keep fixture provenance in the README and contact details out of test data and logs.

Treat package.yaml as canonical and commit the generated Cabal file and Stack lock. Follow the [release checks](CONTRIBUTING.md#release-only-checks) only when preparing a release. Implementation automation needs a scoped issue, acceptance criteria and an explicit launch decision.

## Verification handoff

For [BBB #66](https://github.com/black-belt-badger/black-belt-badger/issues/66),
read the browser guide before inspecting results. Record a prediction, a
counterexample and an unknown. Use the checkout-only Liquid Haskell profile
described in `ci/liquid/README.md`. Review the expected contexts and compare
declarations, exports and behavior witnesses. Record gaps alongside receipts.

## Human decisions and agent reviews

Follow the [BBB maintainer
policy](https://github.com/black-belt-badger/black-belt-badger/blob/main/docs/maintainer-policy.md).
The maintainer holds approval authority for this repository. Use the owning
issue to reach the maintainer and record the decision, scope and stopping point.
Agents may investigate, implement and test within that scope. Return to the
maintainer if the requirement, risk, scope or decision owner changes. Starting
or resuming parked work, running hosted checks, merging and publishing each
require maintainer authorization. When the maintainer requests a green draft PR,
hand back the draft once CI passes.

An independent reviewer did not author the change. A technical verdict applies
to the recorded revision and supplies evidence for the maintainer’s decision.
Follow the [Demo reviewer brief](.agents/agents/haskell-reviewer.md). When
contract
and failure reviews are required, use distinct reviewers on the same candidate
and dependency pins. Link the owning decision from the PR and record the
base and tested head, each reviewer's identity and role, verdict, commands or
other evidence, and outstanding findings. Recheck affected evidence when the
inputs change. For an installed browser claim, identify the Demo archive by
digest, record the API and Client sources resolved in the Cabal plan, and
report what the installed summary and terminal checks observed offline.

No approvals are currently delegated. A delegation is a dated decision on the
owning issue. Record the delegate, repositories, permitted actions, limits,
reserved decisions and expiry. Link the grant from this guide while it applies.
Check the latest entry for expiry, changes or revocation before acting. Record
any change at the same location and update the link here when the delegation
ends.
