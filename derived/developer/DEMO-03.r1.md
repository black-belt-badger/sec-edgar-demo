# DEMO-03.r1 · `Main.main`

When --live has exactly one value, the Demo shall parse the CIK first, look up SEC_USER_AGENT next and configure the Client last. It shall stop with the respective numeric CIK, missing agent or invalid configuration diagnostic on failure. Only after success shall it request recent submissions once, browsing the returned rows or reporting request failure.

**Counterexample** · Treating --live --help as help, sending before validation or requesting history.

**Limit** · D19 stops at the abstract send. Later behavior is source inspection only. No live request or network result was tested.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / main`

Source `Live input` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `cli D15 D16 D17 D18 D19`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
