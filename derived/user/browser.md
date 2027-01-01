# Check the selected filing

If the primary URL is unavailable, does the selection disappear?

[DEMO-09.r1](../developer/DEMO-09.r1.md) · [DEMO-10.r1](../developer/DEMO-10.r1.md) · [DEMO-11.r1](../developer/DEMO-11.r1.md) · [DEMO-12.r1](../developer/DEMO-12.r1.md) · [DEMO-13.r1](../developer/DEMO-13.r1.md) · [DEMO-14.r1](../developer/DEMO-14.r1.md)

## What to expect

The heading and accession remain. The document row reads `Primary document unavailable`. With no selection the screen reads `No recent filings.` instead. Start the recorded browser without arguments. Down selects 2024 and Up returns to 2025. Quit with q, then run again and quit with Esc.

For unattended checks on Linux, use the commands below. The separate terminal plan requires the build tools described in `CONTRIBUTING.md`. Its local pseudo-terminal has 30 rows and 120 columns.

## Reproduce from the archive root

Read offline with no tools. To run the example, use the provided source tree with GHC 9.10.3, Stack 3.11.1 and the locked LTS 24.67 dependencies already prepared. The first dependency build may need network access. The replay uses local inputs.

```sh
stack --system-ghc --no-install-ghc --lock-file error-on-write build sec-edgar-demo
binary=$(stack --system-ghc --no-install-ghc --lock-file error-on-write exec -- which sec-edgar-demo)
stack --system-ghc --no-install-ghc --lock-file error-on-write exec -- bash ci/terminal-smoke.sh --self-test
stack --system-ghc --no-install-ghc --lock-file error-on-write exec -- bash ci/terminal-smoke.sh "$binary"
```

From `src/Demo/Filings.hs` in this archive

```haskell
filingDetails :: Filing -> [Text]
filingDetails f = [heading, identifier, primaryDocument]
  where
    heading = form f <> " filed " <> T.pack (show (filedOn f))
    identifier = "Accession " <> accession f
    primaryDocument = maybe "Primary document unavailable" id (documentUrl f)
```

### Recorded result

```text
PTY lifecycle checks passed (bounded EOF diagnostics, early exit, controlled shutdown, callback and timeout cleanup)
Malformed argument lists reported usage on stderr before live configuration
Redirected --summary passed (both filings in SEC order, empty stderr)
Redirected --summary and --help reported a full device and a closed pipe
Terminal fixture selection passed (empty rows and missing primary document)
Terminal smoke passed (navigation, q/Esc and live-mode configuration)
```

## What could change the result?

The test uses disposable fixtures for absent URLs and empty rows. It also checks EOF diagnostics and cleanup under timeouts. Its validation probes stop before any SEC request. These are Linux observations.

Archive inputs include `fixtures/submissions.json`, `test/Demo/FilingsSpec.hs`, `ci/terminal/Main.hs`, `ci/terminal-smoke.sh`.

[All tasks](index.md) · [Owner index](../developer/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
