# Original Demo CLI and offline replay

From the repository root, run `bash ci/check-quint.sh` with Stack 3.11.1,
GHC 9.10.3 and Java 21 on PATH. The separate locked LTS 24.67 project uses
`Verification.Quint` to compile with Quint 0.35.1 and Apalache 0.62.4 and to
run TLC. Set `EXPECTED_SHA` to require a clean checkout at that exact commit.
The model and tools project live in the checkout outside the Demo source archive.

The model follows [Main](../../app/Main.hs) from dispatch through fixture
read and decode, redirected write, or the live checks. [Filings](../../src/Demo/Filings.hs)
supplies the fixture and the projected form, date and accession. The 24 inputs
are fixed representative cases, traversed once in order. Only `829224`
represents a valid CIK. Credential and sink values represent outcomes, and
`configured` carries no credential data. Each case takes two states plus
one per effect. The locked checker requires exactly 84 generated and 84 distinct
states with an empty queue, and reads all 24 terminal observations from a
separate TLC trace violating `noCompleteReplay` with exit 12.

The independent oracle specifies ordered effects, exit status, channel and
values. `usage` stands for the help text and errors use diagnostic fragments.
A successful zero-row summary selects stdout and emits no bytes. The browser
projection carries the loaded rows, with no claimed process exit (`-1`).
The send effect is an abstract terminal boundary after CIK validation,
credential lookup and client configuration. Only D19 reaches it and its
fingerprint explicitly reads “unexercised offline.” Every other allowed
case has zero sends. Browser selection, terminal lifecycle, archive
provenance and execution past the send boundary are outside this model.

## Offline witnesses

| Cases | Observation | Replay and evidence limit |
| --- | --- | --- |
| D00–D01 | Default recorded mode with two ordered rows or zero rows | [FilingsSpec](../../test/Demo/FilingsSpec.hs) checks ordered projections and empty decode. [Terminal smoke](../terminal/Main.hs) launches the default browser with the packaged sample and sees both filings. Empty browser rendering is outside this replay. |
| D02–D03 | Default mode rejects malformed and absent samples distinctly | [Installed rehearsal](../VerifyInstall.hs) checks `InvalidJson` and an installed-path missing-file diagnostic on stderr with exit 1 and empty stdout. |
| D04–D05 | Redirected summary prints both rows in source order or succeeds with no output | Terminal smoke compares both full lines and empty stderr. Installed rehearsal checks the empty summary through pipes from an empty directory. |
| D06–D08 | Summary rejects corrupt or absent sample. Exact help works with no sample | Installed rehearsal changes only the disposable installed copies and checks exit, streams and diagnostic fragments. |
| D09–D14 | Unknown, wrong-order or wrong-arity argv reports usage | Terminal smoke checks exit 1, empty stdout and stderr equal to help for all six shapes. Installed rehearsal also checks D14 with the sample absent. |
| D15–D18 | Invalid CIK (including `--help` in the value position), absent agent and blank agent | Terminal smoke checks separate diagnostics, exit 1 and empty stdout. Source order establishes the calls preceding each diagnostic. |
| D19 | Abstract protected send boundary | The call sequence is read from Main. Offline replay stops at rejected inputs and never executes a valid live request. |
| D20–D23 | Summary and help fail on a full device or closed pipe | Terminal smoke uses real redirected descriptors for both commands and checks exit 1, empty captured stdout and the expected stderr fragment. |

For D00–D23, the effect list is a model of the source path. The Hspec and CLI
witnesses observe public results. They have no effect instrumentation.

## Negative controls

Each control is checked against the same terminal oracle and must terminate in
TLC exit 12 with the named `exactObservations` violation and the expected
case, effect list, exit, channel and values in the final trace state.

| Step | First rejected pair | Changed observation |
| --- | --- | --- |
| `wrongFlagStep` | D10 | Unknown two-token command looks up the agent and reports it missing. |
| `extraArgStep` | D14 | Extra live argument reaches agent lookup and the missing-agent diagnostic. |
| `agentFirstStep` | D15 | Credential lookup precedes CIK validation. |
| `earlySendStep` | D17 | Send boundary reached with only a CIK check. |
| `helpReadsStep` | D08 | Fixture read reports a missing file instead of successful help. |
| `sortRowsStep` | D04 | Summary emits the older row first. |
| `acceptMalformedStep` | D02 | Corrupt data admits an empty browser. |
| `acceptMissingStep` | D03 | Missing data admits an empty browser. |
| `swallowWriteStep` | D20 | Failed write yields exit 0 with no output. |
