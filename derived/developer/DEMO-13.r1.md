# DEMO-13.r1 · `Main.checkLifecycle`

When a peer ends before a marker or completes the controlled dialogue, the terminal checker shall preserve recent bounded EOF diagnostics and the peer status, including 17 on early exit. On normal shutdown it shall wait for ready, send quit, drain stopped and observe exit 0.

**Counterexample** · Retaining a discarded prefix, hiding exit 17 or sending quit before ready.

**Limit** · The read loop retains an 1800-byte tail. Marker projection omits unrelated terminal bytes.

## Owner and scope

`exe:sec-edgar-terminal-smoke / ci/terminal/Main.hs / checkLifecycle`

Source `PTY lifecycle` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `navigation-terminal P00 P01 P02`

`ci/quint/README.md` · 59 distinct states. Selection, EOF and cleanup also have Linux terminal checks.

Model replay from a checkout · `bash ci/check-quint.sh --navigation-terminal`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
