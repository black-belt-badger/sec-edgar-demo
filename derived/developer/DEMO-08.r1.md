# DEMO-08.r1 · `Demo.Filings.filingSummary`

When projecting a filing for summary, the Demo shall join its form, filing date and accession in that order with single spaces.

**Counterexample** · Substituting the capture date or an accession from another row.

**Limit** · The plain-text projection excludes the URL. Main supplies the line ending.

## Owner and scope

`lib / src/Demo/Filings.hs / filingSummary`

Source `Summary` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.filingSummary`

## Evidence and limits

Selected cases · `cli D04`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
