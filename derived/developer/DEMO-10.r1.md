# DEMO-10.r1 · `Main.browse`

When drawing a recorded list, the Demo shall initially select the first filing when present. Without a selection it shall show No recent filings. in place of filing details.

**Counterexample** · Displaying a missing-primary message or a stale URL for an empty list.

**Limit** · The PTY checks text markers. Exact terminal layout is outside the model.

## Owner and scope

`exe:sec-edgar-demo / app/Main.hs / browse`

Source `Navigation` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.filingDetails`

## Evidence and limits

Selected cases · `navigation-terminal N00 N01 N02 N03`

`ci/quint/README.md` · 59 distinct states. Selection, EOF and cleanup also have Linux terminal checks.

Model replay from a checkout · `bash ci/check-quint.sh --navigation-terminal`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
