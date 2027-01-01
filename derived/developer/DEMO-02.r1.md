# DEMO-02.r1 · `Main.main`

When help or usage is selected, the Demo shall print help to stdout and exit 0 on a successful help write, or print usage to stderr and exit 1 for invalid arguments, before reading data or configuring a client.

**Counterexample** · Requiring installed data or credentials to report usage.

**Limit** · The installed check repeats help and the overlong live invocation with no sample.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / main`

Source `CLI flag routing` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `cli D08 D09 D10 D11 D12 D13 D14`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
