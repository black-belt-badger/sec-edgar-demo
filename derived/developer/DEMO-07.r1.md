# DEMO-07.r1 · `Main.writeOutput`

If a summary or help write fails on a full device or closed pipe, the Demo shall report the write error on stderr and exit 1.

**Counterexample** · Reporting success after a broken pipe.

**Limit** · The Linux checks fail at the sink. Already delivered bytes cannot be recalled.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / writeOutput`

Source `Output failure` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `cli D20 D21 D22 D23`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
