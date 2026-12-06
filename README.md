# sec-edgar-demo

Browse SEC filings in a Brick terminal. The default screen uses two recorded Starbucks 10-K filings. Select a row with ↑ or ↓ to see its date, accession number and primary document URL. Press q or Esc to quit.

```sh
stack run sec-edgar-demo
```

The sample uses `sec-edgar-api` to interpret a real submissions excerpt. To fetch recent filings for another company, set `SEC_USER_AGENT` to your organization and contact email, then run:

```sh
stack run sec-edgar-demo -- --live 829224
```

Live mode makes one submissions request using `sec-edgar-client`. Both modes use the same filing browser. The packaged sample comes from the [EDGAR fixture collection](https://github.com/black-belt-badger/sec-edgar-api/tree/cb32c33ccfde080b1c144e40c0ddd6d6418a5d0b/examples/responses).

## Development

Use Stack 3.11.1. The default compiler is GHC 9.10.3. CI also checks GHC 9.10.2 on Linux. Building requires read access to both private Git dependencies pinned in stack.yaml. The default demo and tests run without SEC access after the build dependencies are available.

Edit package.yaml and commit the generated Cabal descriptor. Run `bash ci/verify.sh` for strict compilation, discovered Hspec tests, terminal interaction, the live-mode configuration check and a source distribution. The terminal smoke test uses Python 3 and a Unix PTY. See [AGENTS.md](AGENTS.md) for the review workflow.

MIT licensed. Marek Dudek directed the project. OpenAI Codex wrote the initial implementation.
