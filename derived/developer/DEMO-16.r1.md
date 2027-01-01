# DEMO-16.r1 · `Main.checkPlan`

When validating the installation plan, the installer shall verify the Demo archive path and digest for both local units, the published origins and source and descriptor digests for API, Client and its internal unit and each of the six direct dependencies. It shall refuse each substitution or missing edge without a success receipt.

**Counterexample** · Accepting matching versions and hashes with a severed dependency.

**Limit** · The bounded fixture has five units. The installed run checks actual dependencies.

## Owner and scope

`install / ci/VerifyInstall.hs / checkPlan`

Source `Installed origins` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `origins O05 O06 O07 O08 O09 O10 O11 O12 O13 O14`

`ci/quint/README.md` · 30 distinct states. Five fixture units cover origin and dependency decisions. Check actual files separately.

Model replay from a checkout · `bash ci/check-quint.sh --origins`

Offline verifier from the archive or checkout · `bash ci/verify-install.sh --check-origins`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
