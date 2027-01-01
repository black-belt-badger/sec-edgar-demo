# Original Demo Quint checks

From the repository root, run `bash ci/check-quint.sh` with Stack 3.11.1,
GHC 9.10.3 and Java 21 on PATH. The separate locked LTS 24.67 project uses
`Verification.Quint` to compile with Quint 0.35.1 and Apalache 0.62.4 and to
run TLC. Set `EXPECTED_SHA` to require a clean checkout at that exact commit.
The model and tools project live in the checkout outside the Demo source archive.

## CLI and offline replay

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
case has zero sends. The CLI model stops at the browser or send boundary
when either is reached. It also excludes archive provenance.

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

## Filing selection and terminal lifecycle

Run `bash ci/check-quint.sh --navigation-terminal` with the same prerequisites.
CI runs both commands in the same job for the exact PR head, proposed merge
and main push. [DemoNavigationTerminal.qnt](DemoNavigationTerminal.qnt)
traverses four selection and five lifecycle cases once, in order. The
checker requires 59 generated and 59 distinct states with an empty queue.
A separate trace must reach all nine terminal observations in 59 states
and end with TLC exit 12 for `noCompleteReplay`. The independent case oracle
compares complete frame sequences, event order, outcome and resource state.

### Selection witnesses

| Case | Model observation | Offline witness |
| --- | --- | --- |
| N00 | Draw 2025, Down to 2024, Up to 2025, then q and exit 0 | [Terminal smoke](../terminal/Main.hs) observes the first full URL, distinct document names across Down and Up, and successful exit. [FilingsSpec](../../test/Demo/FilingsSpec.hs) checks both rows' exact heading, accession and URL. |
| N01 | Draw 2025, then Esc and exit 0 | Terminal smoke starts a separate offline PTY session and checks successful exit. |
| N02 | Empty input displays `No recent filings.`, then q and exit 0 | FilingsSpec checks empty decode. Terminal smoke observes the empty screen using a disposable data directory. |
| N03 | The selected filing keeps its heading, accession and fallback, then q and exit 0 | FilingsSpec compares the exact three lines. Terminal smoke checks the fallback and looks for unexpected document markers in the sampled output with a disposable fixture. |

The model's row IDs denote the two recorded filing identities. Frame lines
are the logical detail projection. The PTY observes text markers and exit,
while Hspec checks exact line content and count. The offered Down after
q or Esc in N00 and N01 exercises model termination. The PTY sessions
end at the quit key. List-end saturation, terminal cursor and ANSI rendering
are outside the model. The legacy ownership route stays covered in FilingsSpec.

### Harness lifecycle witnesses

| Case | Model observation | Offline witness from `terminal-smoke.sh --self-test` |
| --- | --- | --- |
| P00 | EOF before `missing-marker` reports a recent screen without the discarded prefix and returns peer exit 0 | The missing peer writes a prefix, a 4096-byte filler and a different screen. The actual diagnostic must contain the marker and screen and omit the prefix. |
| P01 | EOF before the marker preserves the early diagnostic and peer exit 17 | The early peer exits 17 and the test checks both status and diagnostic. |
| P02 | Seek and see `ready`, send `quit`, drain `stopped`, exit 0 | The finish peer requires the quit command and emits the shutdown marker. |
| P03 | Ready peer aborts with the callback diagnostic and releases resources | The deliberate callback failure propagates. The handshake PID disappears from `/proc` and the verifier's fd count returns to baseline. |
| P04 | Ready peer blocks awaiting `never-shown`. The deadline aborts with `ChildTimeout` and releases resources | The test confirms the ready marker preceded the blocked read, catches the typed timeout, and applies the same PID and fd checks. |

The model admits a successful PID handshake. Marker detection and the
1800-byte tail are projected onto significant transcript fragments. Each
abort admits only cleanup events. The inner helper stops the process group
before reaping, then completes the reaper and inner descriptor cleanup
before the outer PTY bracket releases the master. The model groups the
inner completions because they can overlap. An abort has no returned peer
exit status, represented by `-1` in its fingerprint. Invalid handshakes, allocation
failures, kernel and signal behavior, timer precision and cleanup races
remain outside these fixed traces. The self-test supplies the Linux-specific
process and descriptor observations.

### Negative controls

Each faulty step must produce TLC exit 12, an `exactObservations` violation
and the full expected terminal fingerprint for its paired case.

| Step | Case | Changed observation |
| --- | --- | --- |
| `staleDocumentStep` | N00 | The 2024 frame pairs its own heading and accession with the 2025 URL. |
| `missingLineStep`, `fourthLineStep` | N00 | Frames omit or duplicate the document line. |
| `ignoredQuitStep` | N00 | q leaves the next Down enabled, draws 2024 again and records no process exit. |
| `unboundedEofStep` | P00 | The missing-marker diagnostic retains the discarded prefix. |
| `lostExitStep` | P01 | The marker failure remains, but exit 17 becomes exit 0. |
| `skipReadyStep` | P02 | The dialogue sends quit without observing ready. |
| `callbackLeakStep` | P03 | The helper leaves its reader descriptors owned after the callback abort. |
| `blockedPeerStep` | P04 | The timed-out peer remains alive at return. |
| `lostTimeoutStep` | P04 | The timeout is misclassified as a callback failure. |

## Installed origins

Run `bash ci/check-quint.sh --origins` and
`bash ci/verify-install.sh --check-origins`. The first command checks
[DemoOrigins.qnt](DemoOrigins.qnt). The second replays
[the installer’s own decisions](../VerifyInstall.hs) offline against the
locked descriptors and a five-unit Cabal plan fixture. Each control starts
from intact evidence. The verifier checks the diagnostic and the absence
of an installed success receipt after each refusal. It rechecks the intact
plan at the end. The full installation repeats the controls on its actual
plan before writing `.ci/installed.json`.

| IDs | Observation | Rejected change |
| --- | --- | --- |
| O00, O01 | Select the revision-zero digest alone or after revision one with a different digest | Count all records or choose the first revision |
| O02, O03, O04 | Reject no match, duplicate zero or only revision one | Supply a default, keep the first duplicate or fall back to another revision |
| O05 | Accept both local Demo units and the three published library units with intact origins and dependencies | The following cases change one condition each |
| O06, O07, O08 | Refuse a different path with identical bytes, a substituted source digest or a changed API descriptor digest | Ignore the corresponding comparison |
| O09, O10 | Require Client → internal and internal → API separately | Keep all units and hashes while removing just that direct dependency |
| O11–O14 | Require library → API, executable → library, executable → API and executable → Client | Drop one direct dependency at a time |

Eight further checks run on both plans outside the model. The verifier
changes the API source digest, substitutes a different Client repository
and changes each Client digest across the whole package. It also changes
each digest on the public or internal Client alone. A one-unit change
creates conflicting origins for the same package version and must fail
during plan decoding.

The model traverses the 15 cases once, with pending and decided states.
The checker requires 30 distinct states and an empty queue, replays all
15 verdicts through `noCompleteReplay`, then checks the exact prefix and
first differing verdict of 14 faults under `exactOrigins`. Both types of
witness require TLC exit 12. Lock lists have at most two records for one
package and version. Path and digest values are equality classes. The
offline fixture uses a small regular file for path and byte comparison.
Only the installation checks the signed index selection, actual archive,
store receipts, executable and terminal behavior. These are local Demo
installation checks. They grant no live access or general filesystem
or kernel guarantee.
