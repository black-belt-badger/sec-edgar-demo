# Contributor and agent workflow

Start with the [working agreement](.agents/workflow-v1.md), the owning issue and the [user guide](README.md). Use the [contributor commands](CONTRIBUTING.md) and [reviewer brief](.agents/agents/haskell-reviewer.md) for the shipped browser. [Issue #1](https://github.com/black-belt-badger/sec-edgar-demo/issues/1) covers the proposed filing finder and archive.

Before editing, record the caller, expected behavior, counterexample, scope and stopping point. Verify the numbered branch in GitHub Development. Inspect the diff, run [everyday checks](CONTRIBUTING.md#everyday-checks) and review [the installed executable](CONTRIBUTING.md#installed-archive-rehearsal) on the proposed commit. Keep dated evidence, CI attempts and gaps on the PR.

Keep Brick rendering and keyboard events in app/. Put reusable behavior under src/ and discovered Hspec modules under test/. Use public imports from the pinned EDGAR libraries. Keep live SEC traffic explicit and outside automated tests. Exercise changed navigation through the terminal smoke test. Keep fixture provenance in the README and contact details out of test data and logs.

Treat package.yaml as canonical and commit the generated Cabal file and Stack lock. Follow the [release checks](CONTRIBUTING.md#release-only-checks) only when preparing a release. Implementation automation needs a scoped issue, acceptance criteria and an explicit launch decision.
