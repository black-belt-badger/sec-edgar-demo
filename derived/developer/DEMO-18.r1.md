# DEMO-18.r1 · `Main.verifySmoke`

When rehearsing the installed executable, the verifier shall check fixture paths and bytes, run the archived terminal tests from an empty directory without a data override and exercise empty, corrupt and missing installed copies with distinct outcomes.

**Counterexample** · Passing because the checkout fixture remains accessible.

**Limit** · Fixture changes occur only in the disposable installation. The CLI model abstracts file access.

## Owner and scope

`install / ci/VerifyInstall.hs / verifySmoke`

Source `Installed data` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.loadSample`

## Evidence and limits

Selected cases · `cli D02 D03 D05 D06 D07 D08 D14`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
