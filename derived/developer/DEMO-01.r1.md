# DEMO-01.r1 · `Main.classifyArgs`

When the browser receives arguments, the Demo shall choose recorded mode for no arguments, summary for --summary, help for --help and live validation for exactly --live and one value. It shall route all other argument lists to usage.

**Counterexample** · Accepting a trailing argument after the CIK or treating two flags as a valid mode.

**Limit** · Liquid checks mode arity. Exact flag matching also needs executable tests.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / classifyArgs`

Source `CLI mode arity` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `cli D00 D04 D08 D09 D10 D11 D12 D13 D14`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
