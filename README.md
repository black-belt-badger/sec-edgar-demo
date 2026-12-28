# sec-edgar-demo

Browse SEC filings in a Brick terminal. The default screen uses two recorded Starbucks 10-K filings. Select a row with ↑ or ↓ to see its date, accession number and primary document URL. Press q or Esc to quit.

```sh
stack run sec-edgar-demo
```

The sample uses `sec-edgar-api` to interpret a real submissions excerpt. To fetch recent filings for another company, set `SEC_USER_AGENT` to your organization and contact email, then run:

```sh
stack run sec-edgar-demo -- --live 829224
```

Live mode makes one recent-submissions request using `sec-edgar-client`. Both modes use the same filing browser. The packaged `fixtures/submissions.json` is the [Starbucks submissions excerpt](https://github.com/black-belt-badger/sec-edgar-api/blob/cb32c33ccfde080b1c144e40c0ddd6d6418a5d0b/examples/responses/submissions.json) captured on December 6, 2026 UTC. It preserves two 10-K rows and the historical-file reference from that response.

## Development

Use Stack 3.11.1 and GHC 9.10.3. CI also checks GHC 9.10.2 on Linux. Stack fetches EDGAR API and Client 0.1.0.0 from Hackage using the revisions in `stack.yaml` and the hashes in `stack.yaml.lock`. A fresh checkout builds without GitHub credentials or sibling checkouts. The demo’s default mode and its tests run offline once the build dependencies are available.

Run `bash ci/verify.sh` before submitting changes. To check the installed browser from a clean Git checkout, run `python3 ci/verify_install.py`. See the [contributor workflow](https://github.com/black-belt-badger/sec-edgar-demo/blob/8fac1e394ab7d4c7c994e41d9179a86d18793c79/CONTRIBUTING.md) for prerequisites, locked dependencies and release checks.

The [offline archive requirements review](https://github.com/black-belt-badger/sec-edgar-demo/blob/779c515249f36c6b7c11a7ab3b859c03e08e144a/docs/archive-requirements.md) records the library gaps and proposed first increment for the [filing finder and resumable archive](https://github.com/black-belt-badger/sec-edgar-demo/issues/1).

MIT licensed. Marek Dudek directed the project. OpenAI Codex wrote the initial implementation.
