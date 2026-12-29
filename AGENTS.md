# Contributor and agent workflow

Start with the [working agreement](.agents/workflow-v1.md), the owning issue and the [user guide](README.md). Use the [contributor commands](CONTRIBUTING.md) and [reviewer brief](.agents/agents/haskell-reviewer.md) for the shipped browser. [Issue #1](https://github.com/black-belt-badger/sec-edgar-demo/issues/1) covers the proposed filing finder and archive.

Before editing, record the caller, expected behavior, counterexample, scope and stopping point. Verify the numbered branch in GitHub Development. Inspect the diff, run [everyday checks](CONTRIBUTING.md#everyday-checks) and review [the installed executable](CONTRIBUTING.md#installed-archive-rehearsal) on the proposed commit. Keep dated evidence, CI attempts and gaps on the PR.

Keep Brick rendering and keyboard events in app/. Put reusable behavior under src/ and discovered Hspec modules under test/. Use public imports from the pinned EDGAR libraries. Keep live SEC traffic explicit and outside automated tests. Exercise changed navigation through the terminal smoke test. Keep fixture provenance in the README and contact details out of test data and logs.

Treat package.yaml as canonical and commit the generated Cabal file and Stack lock. Follow the [release checks](CONTRIBUTING.md#release-only-checks) only when preparing a release. Implementation automation needs a scoped issue, acceptance criteria and an explicit launch decision.

## Human decisions and agent reviews

Demo follows the [SEC/EDGAR API ownership guidance](https://github.com/black-belt-badger/sec-edgar-api/blob/11552b5039c11173ec15cb0d4bfe1de8b547ff5d/.agents/HARNESS.md#human-decisions-and-agent-reviews).
Marek is the sole human maintainer and holds approval authority. Record his
decision, scope and stopping point on the owning issue. Agents may investigate,
implement and test within that scope. Return to Marek if the requirement,
risk, scope or decision owner changes. Starting or resuming parked work,
running hosted checks, merging and publishing each require his authorization.
When Marek asks for a green draft PR, hand him the draft once CI passes.

Independent reviews supply technical evidence for Marek's decision. Follow
the [Demo reviewer brief](.agents/agents/haskell-reviewer.md). When contract
and failure reviews are required, use distinct reviewers on the same candidate
and dependency pins. Link the owning decision from the PR and record the
base and tested head, each reviewer's identity and role, verdict, commands or
other evidence, and outstanding findings. Recheck affected evidence when the
inputs change. For an installed browser claim, identify the Demo archive by
digest, record the API and Client sources resolved in the Cabal plan, and
report what the installed summary and terminal checks observed offline.

Marek has delegated no approvals. When a contributor joins, record their
name and role here. Link Marek's dated decision on the owning issue and
specify the person, projects, permitted decisions, limits and decisions
reserved to Marek. Update both records when a delegation changes or ends.
