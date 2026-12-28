# Reviewing sec-edgar-demo

Follow the [working agreement](../workflow-v1.md). Read the issue and the
[user guide](../../README.md), then inspect the diff from the recorded base to
the proposed head. Report each defect with a file, line, reproduction command
and expected and observed behavior. Flag missing regression tests and claims
you could not verify.

- **Compatibility.** Check the public `Demo.Filings` exports and signatures,
  package bounds, supported compilers, CLI flags and help. Keep rendering and
  key handling in `app/`. Check sample attribution, SEC order, accession,
  date, primary document URL and malformed input in the discovered Hspec tests.
- **Terminal.** Run the [everyday checks](../../CONTRIBUTING.md#everyday-checks).
  In the PTY, verify that Down selects the 2024 document and Up returns to
  2025. Verify q and Esc separately. Trace the invalid CIK and missing or blank
  user agent paths through `app/Main.hs`. Each must exit with its diagnostic
  before `Client.execute`. Never supply real contact details or send a request.
- **Packaging.** Run the [installed archive rehearsal](../../CONTRIBUTING.md#installed-archive-rehearsal).
  Check Hpack output, the Stack lock, archive contents and the Cabal plan.
  Match the Demo library and executable to the recorded local tarball by
  SHA-256. Match API and Client to their signed Hackage sources and locked
  Cabal revisions. Require the installed PTY to pass with no data override
  and missing installed data to produce a specific file error, even with
  the checkout sample present.

On the PR, date the findings and give the exact revisions, commands, results,
CI jobs and outstanding evidence. Revisit affected checks after a head change.
Keep integration and publication decisions separate.
