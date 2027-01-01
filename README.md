# sec-edgar-demo

In the 0.1.1.1 source archive, start with `derived/user/index.md` for the
offline summary, keyboard navigation and installed library checks.
Follow `derived/developer/index.md` to the four public declarations, their
owners and the limits of the checks. Online, read the [offline guide](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/derived/user/index.md)
and the [declaration index](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/derived/developer/index.md).
The 0.1.1.0 archive predates these guides.

Browse SEC filings in a Brick terminal. The default screen uses two recorded Starbucks 10-K filings. Select a row with ↑ or ↓ to see its date, accession number and primary document URL. Press q or Esc to quit.

```sh
stack run sec-edgar-demo
```

With version 0.1.1.0 or later, run `sec-edgar-demo --summary` to print the recorded filings without opening the browser. From a checkout, use Stack to save the summary to a file.

```sh
stack run sec-edgar-demo -- --summary > filings.txt
```

Each line gives the form, filing date and accession number in the sample's original order.

```text
10-K 2025-11-14 0000829224-25-000114
10-K 2024-11-20 0000829224-24-000057
```

The [Starbucks filing example on Side Gig](https://side-gig.tech/sec-edgar-for-haskell/#which-annual-reports-are-in-the-sample) follows the first accession number to the 2025 Form 10-K and shows where to find the stored-value card figures.

The summary needs no terminal, network access or `SEC_USER_AGENT`. A missing or invalid sample or a failed output write produces a diagnostic on stderr and a nonzero exit status.

The sample uses `sec-edgar-api` to interpret a real submissions excerpt. To fetch recent filings for another company, set `SEC_USER_AGENT` to your organization and contact email, then run:

```sh
stack run sec-edgar-demo -- --live 829224
```

Live mode makes one recent-submissions request using `sec-edgar-client` and opens the same browser as the default command. It does not retrieve historical files. The packaged `fixtures/submissions.json` is the [Starbucks submissions excerpt](https://github.com/black-belt-badger/sec-edgar-api/blob/cb32c33ccfde080b1c144e40c0ddd6d6418a5d0b/examples/responses/submissions.json) captured on December 6, 2026 UTC. It preserves two 10-K rows and the historical-file reference from that response.

## Development

When building with Cabal, use `sec-edgar-api >= 0.1.2 && < 0.1.4` and
`sec-edgar-client >= 0.1.1 && < 0.1.4` together with the Client's own
API bounds. If you pinned API 0.1.1.0, update that pin. It can show the
wrong primary document link for an older ownership filing.

Use Stack 3.11.1 with LTS 24.67 and GHC 9.10.3. CI also checks GHC 9.10.2 and the opt-in LTS 25.3 plan with GHC 9.12.5 on Linux. Stack fetches EDGAR API and Client 0.1.3.1 from Hackage using the revisions in `stack.yaml` and the hashes in `stack.yaml.lock`. A fresh checkout builds without GitHub credentials or sibling checkouts. The demo’s default mode and its tests run offline once the build dependencies are available.

Run `bash ci/verify.sh` before submitting changes. To check the installed summary and browser from a clean Git checkout, run `bash ci/verify-install.sh`. See the [installed archive rehearsal](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/CONTRIBUTING.md#installed-archive-rehearsal) in `CONTRIBUTING.md` for prerequisites, locked dependencies and release checks. The [review policy](https://github.com/black-belt-badger/sec-edgar-demo/blob/fa377dcd5736a70f4cb1a3276fcaca3308435e00/AGENTS.md#human-decisions-and-agent-reviews) in `AGENTS.md` covers approval and delegation.

The [offline archive requirements review](https://github.com/black-belt-badger/sec-edgar-demo/blob/779c515249f36c6b7c11a7ab3b859c03e08e144a/docs/archive-requirements.md) records the library gaps and proposed first increment for the [filing finder and resumable archive](https://github.com/black-belt-badger/sec-edgar-demo/issues/1).

MIT licensed. Marek Dudek directed the project. OpenAI Codex wrote the initial implementation.
