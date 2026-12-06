# Contributor and agent workflow

Start with the README and owning issue. Record the observable behavior, scope and verification before implementation. Use a focused branch, inspect the diff, run `bash ci/verify.sh`, and review the exact proposed commit and its CI before merging. Record evidence and remaining gaps in the PR.

Keep Brick rendering and keyboard events in app/. Put reusable behavior under src/ and discovered Hspec modules under test/. Use public imports from the pinned EDGAR libraries. Keep live SEC traffic explicit and outside automated tests. Exercise changed navigation through the terminal smoke test. Keep fixture provenance in the README and contact details out of test data and logs.

Treat package.yaml as canonical and commit the generated Cabal file and Stack lock. Run the same verification locally and in CI. Before a release, check the source archive, dependency accessibility and installation from clean inputs. Implementation automation needs a scoped issue, acceptance criteria and an explicit launch decision.
