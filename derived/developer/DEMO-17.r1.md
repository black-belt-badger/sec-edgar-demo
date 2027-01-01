# DEMO-17.r1 · `Main.rehearse`

When installing from the local source archive, the installer shall compare the archived sample with the checkout and check the planned binary, store receipts and installed data before recording success.

**Counterexample** · Trusting a different binary or a changed fixture with the same name.

**Limit** · Only plan admission is modeled. File bytes and installed execution require the installed rehearsal.

## Owner and scope

`install / ci/VerifyInstall.hs / rehearse`

Source `Fixture identity` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `origins O05`

`ci/quint/README.md` · 30 distinct states. Five fixture units cover origin and dependency decisions. Check actual files separately.

Model replay from a checkout · `bash ci/check-quint.sh --origins`

Offline verifier from the archive or checkout · `bash ci/verify-install.sh --check-origins`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
