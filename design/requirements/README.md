# Original Demo requirements

An empty list shows `No recent filings.`. A selected filing without a URL
still has an accession and shows `Primary document unavailable`. Malformed
input fails before a screen or summary. Compare DEMO-05, DEMO-09 and
DEMO-10 in [the requirements](requirements.tsv).

## Local decisions and library boundaries

These local r1 identifiers record existing behavior of the 0.1.1.0 tree
for [Demo #47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47)
on 1 January 2027, following the [#46 landing](https://github.com/black-belt-badger/sec-edgar-demo/commit/c5921a34f69e89bce26c26c6e35500c65de9a8f4).
Source names identify areas in the reviewed behavior table. They refer
to the [browser guide](../../README.md), the [everyday and installed
checks](../../CONTRIBUTING.md) and the [model and witness guide](../../ci/quint/README.md).
The first twelve clauses concern Demo behavior. The remaining six concern
the verification programs. This record adds no API, Client or SEC guarantee.

| IDs | Owner context and supporting evidence |
| --- | --- |
| 01–03, 06–07, 10–12 | [Application Main](../../app/Main.hs) in exe:sec-edgar-demo. Classifier, output and browser dispatch. D00–D23 and N00–N03 with the executable smoke checks. |
| 04–05, 08–09 | [Demo.Filings](../../src/Demo/Filings.hs) in lib. [FilingsSpec](../../test/Demo/FilingsSpec.hs) checks content and order. The terminal checks markers and process exits. |
| 13–14 | [Terminal Main](../../ci/terminal/Main.hs) in exe:sec-edgar-terminal-smoke. P00–P04 and the Linux self-test check the dialogue, EOF and cleanup. The C helper runs outside Liquid Haskell. |
| 15–18 | [Installer Main](../../ci/VerifyInstall.hs) in install. O00–O14 cover descriptor selection and plan admission. The actual installation supplies the file, process and store evidence. |

In [support.tsv](support.tsv), Applies lists the decisions used by each
component. The Check column identifies its local obligation. The application
calls the library's `filingSummary` and `filingDetails` for DEMO-08 and
DEMO-09. The library owns both projections.

The [Quint runner](../../ci/quint/app/Main.hs) checks bounded traces.
D09 exercises invalid arguments under DEMO-02. D20 exercises a failed
write under DEMO-07. The [terminal smoke test](../../ci/terminal/Main.hs)
observes actual exits and streams for those cases. It also checks selection
and child cleanup. The [installer](../../ci/VerifyInstall.hs) checks the
archive and installed files. A model trace alone cannot verify those bytes.

[Draft 3 as approved on 30 December 2026](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983)
governs the two indexed libraries at 0.1.3.0 revision zero.
[Draft 2 §3](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8201869646)
and [its amendments](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237205121)
assign CIK parsing to API-03.r1, response interpretation to API-02.r2,
recent rows to API-05/06.r1 and URL construction to API-09.r2.
CLIENT-01–06.r1 and CLIENT-11.r1 govern configured execution. The Demo
uses `execute` with `prepareSubmissions`. It never needs a primary read
to draw a row. USE-01 leaves accurate identification and aggregate pacing
to live callers. USE-02/03 leave selection and provenance with the caller.

The [fixture](../../fixtures/submissions.json) is a Starbucks excerpt
captured 6 December 2026 UTC. Its SHA-256 is
`f589e86103ddca761d0dec406f40eb94744719b45a3d12d59472f8febbb7b74f`.
The two filing dates are 14 November 2025 and 20 November 2024.
Neither is the capture date. The supplied historical reference triggers
no traversal.

## Reading and maintaining these records

[requirements.tsv](requirements.tsv) owns each EARS clause once across
the participating functions. Read Trigger and Response together. Unwanted
gives a distinguishing failure. Witness gives the model group followed
by selected case keys. Follow the Source area to the full input, expected effect,
forbidden effect and check in [behaviors.tsv](../../ci/liquid/behaviors.tsv).
Compare the owner and event against [assignments.tsv](../../ci/liquid/assignments.tsv).
Keep independent expectations separate from the implementation.

[bindings.tsv](bindings.tsv) groups spellings by public route and defining
module. Slash-separated numbers share the first prefix and refer to the
revisions in the requirements table. These groups describe participants.
The Owner column identifies the responsible decision point. Instances follow
their type. A shared spelling covers both type and constructor where defined.
Only constructors exported by the Haskell module are public.
`private` marks implementation support.

[support.tsv](support.tsv) gives local obligations for the build and tools.
Each declaration outside the library inherits its module's role in **each**
[invocation](../../ci/liquid/contexts), including repeated builds of the
same source. Join [modules.tsv](../../ci/liquid/modules.tsv) on the context
and module for the exact path. Resolve named areas in the behavior table.
Compare the inventory with the GHC declaration and export reports, actual
plans, tracked files and both distributions as described in the
[profile guide](../../ci/liquid/README.md). Hpack owns the root and Quint descriptors. The terminal descriptor is separate.
Cabal's Paths and PackageInfo modules and the discovered test driver belong
to the generating component. They carry no independent public promises.
Third-party tools remain external. Fixtures and expected results belong to
their consuming test or example. A script's forwarding obligation gives no
assurance about a remote service.

Use the [contributor commands](../../CONTRIBUTING.md) to check changed
inputs. Keep a separate diagnostic for each missing ID, stale revision,
swapped owner, missing context or skipped witness, then replay an unaffected
case. Preserve [exclusions](../../ci/liquid/exclusions.tsv) beside the
results. A zero-constraint receipt shows activation only. Check local
tool obligations against the recorded runs before inferring coverage.

## Release inputs for 0.1.1.1

The [#48 decision](https://github.com/black-belt-badger/sec-edgar-demo/issues/48#issuecomment-8283873173)
pins API and Client 0.1.3.1 for the installation check. DEMO-15.r1 keeps
its singleton rule and witnesses. Only the version in the trigger changes
from the [0.1.3.0 pins at the #47 landing](https://github.com/black-belt-badger/sec-edgar-demo/blob/a71e390981bd0247afe05848b8e10220d4639fa2/design/requirements/requirements.tsv).
See the [current source and index inputs](../../CONTRIBUTING.md#installed-archive-rehearsal).
The eight additional origin controls exercise DEMO-16.r1 outside Quint.

## Historical evidence on 1 January 2027

Reconciliation at `200386582595c4044855ab46df3189dbb995952b` uses the full
run on `4f9d82f9df26fd603ce033b1b02f812d7693db70`. Only the maintainer
profile guide changed between them. The GHC 9.10.3 profile plan SHA-256 was
`fef09f57343db798a9f4551763e7d693564af0b66c3266878b9640b4494a3718`.
Keep LTS 24.67 and the separate Liquid and Stack runner pins in the
profile guide.

* Seven Haskell sources ran in six contexts. Six ship. The Quint runner
  stays in the checkout. The false refinement and six implementation
  faults failed. The three zero-constraint receipts establish activation.
  The four exclusions cover awaitMarker, drain, rehearse and release.
  No general I/O or termination guarantee follows.
* CLI, navigation with lifecycle and origin exploration exhausted 84,
  59 and 30 distinct states respectively, with 9, 10 and 14 faulty
  transitions rejected. The seven Hspec examples and Linux PTY checks
  passed. The CLI model stops before browsing or actual transport.
  N02 and N03 add separate disposable terminal fixtures.
* The installed Cabal archive SHA-256 was
  `2d5d2c33c31f7ec6ffcbb0841e7058726ba8706eea33551e12dcb8742c0c6cd4`.
  The signed index state was `2026-12-30T20:45:55Z`. The rehearsal
  checked Client → internal, internal → API, Demo library → API and
  executable → library, API and Client. Each missing edge caused its own
  refusal without a success receipt. See the [earlier contributor guide](https://github.com/black-belt-badger/sec-edgar-demo/blob/a71e390981bd0247afe05848b8e10220d4639fa2/CONTRIBUTING.md#installed-archive-rehearsal) for those source digests.
  The installed browser and summary rejected
  missing and corrupt data. Empty summary succeeded with no output.
  These observations apply to the tested archive and Linux environment.
