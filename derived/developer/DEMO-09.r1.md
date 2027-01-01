# DEMO-09.r1 · `Demo.Filings.filingDetails`

When a filing is selected, the Demo shall show three logical detail rows for its form and filing date, accession and primary URL. If the URL is absent, it shall keep the first two rows and show Primary document unavailable.

**Counterexample** · Hiding a selected filing with no URL or showing the previous document.

**Limit** · Liquid checks the count. Hspec checks content including the legacy owner. API-09 owns candidate URLs.

## Owner and scope

`lib / src/Demo/Filings.hs / filingDetails`

Source `Filing identity` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.filingDetails`

## Evidence and limits

Selected cases · `navigation-terminal N00 N03`

`ci/quint/README.md` · 59 distinct states. Selection, EOF and cleanup also have Linux terminal checks.

Model replay from a checkout · `bash ci/check-quint.sh --navigation-terminal`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
