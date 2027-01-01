# DEMO-06.r1 · `Main.main`

When --summary has decoded the sample and writes succeed, the Demo shall print one summary line per filing in source order without a terminal, credentials or network and exit 0 with empty stderr. Empty input shall produce zero lines.

**Counterexample** · Printing headings, a blank line for zero rows or the older accession first.

**Limit** · An empty decoded list differs from a missing file.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / main`

Source `Summary` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.filingSummary`

## Evidence and limits

Selected cases · `cli D04 D05`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
