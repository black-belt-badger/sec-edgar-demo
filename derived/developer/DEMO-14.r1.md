# DEMO-14.r1 · `Main.checkLifecycle`

If the callback fails or a read times out, the terminal checker shall distinguish the callback failure from ChildTimeout and check that the child disappears and the descriptor count returns to baseline.

**Counterexample** · Keeping a blocked child or leaking descriptors after abort.

**Limit** · Linux observations after a successful handshake. No general kernel, timer or cleanup race guarantee.

## Owner and scope

`exe:sec-edgar-terminal-smoke / ci/terminal/Main.hs / checkLifecycle`

Source `PTY lifecycle` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Evidence and limits

Selected cases · `navigation-terminal P03 P04`

`ci/quint/README.md` · 59 distinct states. Selection, EOF and cleanup also have Linux terminal checks.

Model replay from a checkout · `bash ci/check-quint.sh --navigation-terminal`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
