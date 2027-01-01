# DEMO-04.r1 · `Demo.Filings.loadSample`

When recorded or summary mode loads data, the Demo shall resolve fixtures/submissions.json through the package data path. If missing, the executable shall fail with the file diagnostic on stderr and no stdout.

**Counterexample** · Using the checkout sample as a fallback in an installed run.

**Limit** · The file read can raise an I/O exception. A decoder Left is a different result.

## Owner and scope

`lib / src/Demo/Filings.hs / loadSample`

Source `Installed data` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.loadSample`

## Evidence and limits

Selected cases · `cli D00 D03 D04 D07`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
