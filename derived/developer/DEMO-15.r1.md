# DEMO-15.r1 · `Main.selectDescriptor`

When descriptorPin filters the lock for each published 0.1.3.0 dependency, the installer shall require exactly one matching revision-zero record with valid digest and size syntax. A separate revision-one record shall not disqualify it.

**Counterexample** · Picking a duplicate, accepting only revision one or defaulting a missing pin.

**Limit** · Liquid checks singleton selection. Parsing, source trust and actual hashes require other checks.

## Owner and scope

`install / ci/VerifyInstall.hs / selectDescriptor`

Source `Installed origins` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `origins O00 O01 O02 O03 O04`

`ci/quint/README.md` · 30 distinct states. Five fixture units cover origin and dependency decisions. Check actual files separately.

Model replay from a checkout · `bash ci/check-quint.sh --origins`

Offline verifier from the archive or checkout · `bash ci/verify-install.sh --check-origins`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
