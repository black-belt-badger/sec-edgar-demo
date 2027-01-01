# DEMO-05.r1 · `Demo.Filings.decodeSample`

When given sample bytes, the Demo shall interpret them as a 200 recent-submissions response for CIK 829224 and retain ordered or empty rows. On a decoder error it shall return Left and the executable shall report the error on stderr with exit 1 and empty stdout.

**Counterexample** · Accepting malformed JSON as an empty result or sorting the rows.

**Limit** · API-02 and API-05/06 own decoding. This fixture establishes no current filing information.

## Owner and scope

`lib / src/Demo/Filings.hs / decodeSample`

Source `Recorded sample` · Demo #47 / ci/liquid/assignments.tsv. [Approved library decisions](https://github.com/black-belt-badger/black-belt-badger/issues/67#issuecomment-8237293983) dated 30 December 2026. Demo decisions belong to [#47](https://github.com/black-belt-badger/sec-edgar-demo/issues/47) and describe this browser only.

## Follow the declarations

`Demo.Filings` → `Demo.Filings.loadSample`

`Demo.Filings` → `Demo.Filings.decodeSample`

## Evidence and limits

Selected cases · `cli D00 D01 D02 D04 D05 D06`

`ci/quint/README.md` · 84 distinct states. The CLI model stops before browsing or actual transport.

Model replay from a checkout · `bash ci/check-quint.sh`

CLI and terminal checks from a checkout · `bash ci/verify.sh`

Installed archive and dependency checks from a checkout · `bash ci/verify-install.sh`

These local decisions add no library promises. No live access, general kernel guarantee or new installation follows from model checks.

[Evidence index](index.md) · [Reader tasks](../user/index.md)

---

Generated from `design/requirements/` and `design/evidence/` with `node scripts/derive.mjs --offline --write`. `sec-edgar-demo-0.1.1.0` source preview. Hosting pending.
