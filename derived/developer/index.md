# Review sec-edgar-demo-0.1.1.1

[Reader tasks](../user/index.md) · [Replay and boundaries](../diagrams/replay.md) · [Build dependencies](../diagrams/build.md)

[Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

The [#48 decision](https://github.com/black-belt-badger/sec-edgar-demo/issues/48#issuecomment-8283873173) sets the API minimum to 0.1.2 for correct legacy links and keeps the Client minimum at 0.1.1. The installer checks both 0.1.3.1 libraries at revision zero. See the [origin task](../user/origins.md) for the source and descriptor digests, including the Client internal library. A synthetic plan cannot establish what was installed.

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

The [manifest](../manifest.json) records input and output digests. Check the [requirements](../../design/requirements/requirements.tsv) against the original decisions before revising them.

## Decisions

[DEMO-01.r1](DEMO-01.r1.md) · [DEMO-02.r1](DEMO-02.r1.md) · [DEMO-03.r1](DEMO-03.r1.md) · [DEMO-04.r1](DEMO-04.r1.md) · [DEMO-05.r1](DEMO-05.r1.md) · [DEMO-06.r1](DEMO-06.r1.md) · [DEMO-07.r1](DEMO-07.r1.md) · [DEMO-08.r1](DEMO-08.r1.md) · [DEMO-09.r1](DEMO-09.r1.md) · [DEMO-10.r1](DEMO-10.r1.md) · [DEMO-11.r1](DEMO-11.r1.md) · [DEMO-12.r1](DEMO-12.r1.md) · [DEMO-13.r1](DEMO-13.r1.md) · [DEMO-14.r1](DEMO-14.r1.md) · [DEMO-15.r1](DEMO-15.r1.md) · [DEMO-16.r1](DEMO-16.r1.md) · [DEMO-17.r1](DEMO-17.r1.md) · [DEMO-18.r1](DEMO-18.r1.md)

## Public declarations

Each route names the module that exposes the declaration. The next column names its definition. Haddock links are online only. Test these destinations against this build before publication.

Route | Definition | Decisions | Haddock
--- | --- | --- | ---
`Demo.Filings` | `Demo.Filings.decodeSample` | [DEMO-05.r1](DEMO-05.r1.md) | [v:decodeSample](https://hackage-content.haskell.org/package/sec-edgar-demo-0.1.1.1/docs/Demo-Filings.html#v:decodeSample)
`Demo.Filings` | `Demo.Filings.filingDetails` | [DEMO-09.r1](DEMO-09.r1.md) · [DEMO-10.r1](DEMO-10.r1.md) · [DEMO-11.r1](DEMO-11.r1.md) | [v:filingDetails](https://hackage-content.haskell.org/package/sec-edgar-demo-0.1.1.1/docs/Demo-Filings.html#v:filingDetails)
`Demo.Filings` | `Demo.Filings.filingSummary` | [DEMO-06.r1](DEMO-06.r1.md) · [DEMO-08.r1](DEMO-08.r1.md) | [v:filingSummary](https://hackage-content.haskell.org/package/sec-edgar-demo-0.1.1.1/docs/Demo-Filings.html#v:filingSummary)
`Demo.Filings` | `Demo.Filings.loadSample` | [DEMO-04.r1](DEMO-04.r1.md) · [DEMO-05.r1](DEMO-05.r1.md) · [DEMO-18.r1](DEMO-18.r1.md) | [v:loadSample](https://hackage-content.haskell.org/package/sec-edgar-demo-0.1.1.1/docs/Demo-Filings.html#v:loadSample)

## Reviewed inputs

EARS checkpoint `48e27fd7ebd26e20870ae4e2c6fae6f9f36d9ccb`. Earlier offline run `4f9d82f9df26fd603ce033b1b02f812d7693db70` on 2027-01-01 used profile plan SHA-256 `fef09f57343db798a9f4551763e7d693564af0b66c3266878b9640b4494a3718`. GHC 9.10.3, LTS 24.67, Stack 3.11.1, cabal-install 3.16.1.0, Hpack 0.39.6, Liquid Haskell 0.9.10.1.2, Z3 4.13.3, Java 21 and Quint 0.35.1.

The [build diagram](../diagrams/build.md) uses the prepared `sec-edgar-demo-0.1.1.1` profile. Check the current archive, installation and plan separately on [#48](https://github.com/black-belt-badger/sec-edgar-demo/issues/48).

These observations describe the stated inputs. Changed archives, new documentation and hosted access need separate checks. A zero constraint count shows activation only.

**cli** · `ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

**navigation-terminal** · `ci/quint/README.md` · 59 distinct states. Selection, EOF and cleanup also have Linux terminal checks.

**origins** · `ci/quint/README.md` · 30 distinct states. Five fixture units cover origin and dependency decisions. Check actual files separately.

## Check the evidence in a checkout

Read `design/requirements/README.md` for source keys and `ci/liquid/README.md` for proof assumptions. Prepare locked tools separately. Pass the clean revision as `EXPECTED_SHA` before replay.

```sh
ci/check-liquid --prepare
bash ci/check-quint.sh
bash ci/check-quint.sh --navigation-terminal
bash ci/check-quint.sh --origins
bash ci/python-guard.sh
bash ci/verify-install.sh --check-origins
bash ci/verify.sh
ci/check-liquid
bash ci/verify-install.sh
```

## Declarations and contexts

Constraint counts below belong to the earlier offline run. Recheck changed sources with the current profile.

The checkout records `design/evidence/declarations.tsv` and `design/evidence/cases.tsv` list 122 declaration records and 63 group and case pairs. The branch ledger has 16 events. Check module membership separately in each invocation.

Invocation | Module | Source | In archive | Constraints
--- | --- | --- | --- | ---
`lib` | `Demo.Filings` | `src/Demo/Filings.hs` | shipped | 1
`exe:sec-edgar-demo` | `Main` | `app/Main.hs` | shipped | 44
`test:spec` | `Demo.FilingsSpec` | `test/Demo/FilingsSpec.hs` | shipped | 0
`test:spec` | `Main` | `test/Spec.hs` | shipped | 0
`exe:sec-edgar-terminal-smoke` | `Main` | `ci/terminal/Main.hs` | shipped | 44021
`exe:check-demo-cli` | `Main` | `ci/quint/app/Main.hs` | checkout | 0
`install` | `Main` | `ci/VerifyInstall.hs` | shipped | 768

## Excluded from proof

`exe:sec-edgar-terminal-smoke` · `Main` · `awaitMarker` · `Termination depends on PTY reads and the external deadline`

`exe:sec-edgar-terminal-smoke` · `Main` · `drain` · `Termination depends on the PTY reaching EOF`

`install` · `Main` · `rehearse` · `Full installation driver exceeded the 150-second checker limit`

`install` · `Main` · `release` · `Digest literal assertion uses error on invalid input`

## Tools and examples

`lib` · DEMO-04/05/08/09. The library shall expose the four fixture and projection functions only. Counterexample · Expose terminal controls or lose filingDetails. Check · `Filing identity`

`exe:sec-edgar-demo` · DEMO-01–12. The application shall handle argument selection, writes, validation and terminal events outside the library. Counterexample · Perform a live request for an invalid invocation. Check · `CLI flag routing`

`test:spec` · DEMO-04/05/08/09. The driver shall check both recorded identities, empty and malformed inputs, the absent URL and the legacy owner. Counterexample · Only check the number of lines. Check · `Recorded sample`

`exe:sec-edgar-terminal-smoke` · DEMO-01–03 DEMO-06–14. The verifier shall observe redirected streams, selection markers, exits and cleanup using local processes. Counterexample · Miss a stale URL or lose a timeout diagnostic. Check · `PTY lifecycle`

`exe:check-demo-cli` · DEMO-01–18. The checkout runner shall require the specified states, full observations and exact failure fingerprints. Counterexample · Treat an unrelated failure as evidence or skip a case. Check · `Quint runner`

`install` · DEMO-15–18. The driver shall validate origins, receipts, staged binary and data before recording success. Counterexample · Trust the version without dependency edges. Check · `Installed origins`

`ci/check-liquid` · Proof. The driver shall reject an omitted browser or runner, a shipped runner or a false refinement. Counterexample · Conflate checkout membership with shipped membership. Check · `Activation`

`ci/check-quint.sh` · Models. The launcher shall use the selected locked Stack runner. Counterexample · Confuse compiler activation with a model verdict. Check · `Quint runner`

`ci/python-guard.sh` · Packaging. The guard shall enforce an empty Python inventory in each. Counterexample · Omit one archive. Check · `Packaging`

`ci/terminal-smoke.sh` · Terminal. The launcher shall pass the arguments and result through the separate terminal project. Counterexample · Swallow a failing smoke test. Check · `PTY lifecycle`

`ci/terminal/terminal.c` · Terminal. The helper shall request 30 rows and 120 columns and return the ioctl result. Counterexample · Hide a setup failure. Check · `ci/terminal/Main.hs`

`ci/verify-install.sh` · Installation. The launcher shall use the locked install plan and forward the selected mode. Counterexample · Start a fresh installation for the origin-only controls. Check · `Installed origins`

`ci/verify.sh` · Build. The verifier shall check Hpack output, tests, offline smoke and archive fixture identity. Counterexample · Accept a changed archived sample. Check · `Fixture identity`

`.github/workflows/ci.yml` · Build. The workflow shall preserve the compiler, installed and model jobs at their assigned revisions. Counterexample · Reuse another commit's success. Check · `CONTRIBUTING.md`

## Generator

Documentation maintainers own `scripts/derive.mjs` and `scripts/check-views.mjs`. Both are checkout-only Node programs outside Liquid Haskell. Run the latter to test offline generation, inventory drift, links and refusals. With local history through the EARS checkpoint, add `--git` to test the committed and staged outputs in a disposable copy.

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.1` source archive.
