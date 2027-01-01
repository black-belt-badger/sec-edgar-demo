# What does the recorded browser show?

Start with the two recorded Starbucks filings. These tasks follow the original Demo only. A filing reference does not trigger a document download. Stack pins API and Client 0.1.3.1 at revision zero. See the [installation inputs](origins.md) for the signed index and checksums.

## [Print the recorded filings](summary.md)

Will an old file reference add more rows to the summary?

## [Check the selected filing](browser.md)

If the primary URL is unavailable, does the selection disappear?

## [Verify the installed library sources](origins.md)

Could the right version number conceal the wrong source?

## Before replay

Read offline with no tools. To run the example, use the provided source tree with GHC 9.10.3, Stack 3.11.1 and the locked LTS 24.67 dependencies already prepared. The first dependency build may need network access. The replay uses local inputs.

[Offline sequence](../diagrams/replay.md) · [Declarations and evidence](../developer/index.md)

## Find a decision

[DEMO-01.r1](../developer/DEMO-01.r1.md) · `Main.classifyArgs` · When the browser receives arguments

[DEMO-02.r1](../developer/DEMO-02.r1.md) · `Main.main` · When help or usage is selected

[DEMO-03.r1](../developer/DEMO-03.r1.md) · `Main.main` · When --live has exactly one value

[DEMO-04.r1](../developer/DEMO-04.r1.md) · `Demo.Filings.loadSample` · When recorded or summary mode loads data

[DEMO-05.r1](../developer/DEMO-05.r1.md) · `Demo.Filings.decodeSample` · When given sample bytes

[DEMO-06.r1](../developer/DEMO-06.r1.md) · `Main.main` · When --summary has decoded the sample and writes succeed

[DEMO-07.r1](../developer/DEMO-07.r1.md) · `Main.writeOutput` · If a summary or help write fails on a full device or closed pipe

[DEMO-08.r1](../developer/DEMO-08.r1.md) · `Demo.Filings.filingSummary` · When projecting a filing for summary

[DEMO-09.r1](../developer/DEMO-09.r1.md) · `Demo.Filings.filingDetails` · When a filing is selected

[DEMO-10.r1](../developer/DEMO-10.r1.md) · `Main.browse` · When drawing a recorded list

[DEMO-11.r1](../developer/DEMO-11.r1.md) · `Main.handle` · When the user presses Down then Up on the recorded pair

[DEMO-12.r1](../developer/DEMO-12.r1.md) · `Main.handle` · When the user presses unmodified q or Esc

[DEMO-13.r1](../developer/DEMO-13.r1.md) · `Main.checkLifecycle` · When a peer ends before a marker or completes the controlled dialogue

[DEMO-14.r1](../developer/DEMO-14.r1.md) · `Main.checkLifecycle` · If the callback fails or a read times out

[DEMO-15.r1](../developer/DEMO-15.r1.md) · `Main.selectDescriptor` · When descriptorPin filters the lock for each published 0.1.3.1 dependency

[DEMO-16.r1](../developer/DEMO-16.r1.md) · `Main.checkPlan` · When validating the installation plan

[DEMO-17.r1](../developer/DEMO-17.r1.md) · `Main.rehearse` · When installing from the local source archive

[DEMO-18.r1](../developer/DEMO-18.r1.md) · `Main.verifySmoke` · When rehearsing the installed executable

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.1` source archive.
